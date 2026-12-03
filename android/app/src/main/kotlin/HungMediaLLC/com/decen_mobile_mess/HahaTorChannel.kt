package HungMediaLLC.com.decen_mobile_mess

import android.content.BroadcastReceiver
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.ServiceConnection
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.os.SystemClock
import androidx.localbroadcastmanager.content.LocalBroadcastManager
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors
import org.torproject.jni.TorService

/**
 * Phía Kotlin của kênh "haha/tor" (module 5: kết nối relay qua Tor). Phía Dart
 * là `lib/platform/android_tor_platform.dart`.
 *
 * Tor chạy ngay trong tiến trình của Haha nhờ thư viện tor-android của
 * Guardian Project (`TorService`, không cần cài Orbot). Haha giữ một kết nối
 * (bind) tới `TorService` trong lúc dùng Tor; bỏ kết nối thì Tor dừng.
 *
 * Dart -> Kotlin:
 *   start       -> {status, socksPort?} (bắt đầu khởi động nếu chưa chạy)
 *   status      -> {status, socksPort?}
 *   stop        (dừng Tor)
 *   deleteData  (xoá khẩn cấp: dừng Tor rồi xoá dữ liệu của Tor trên máy)
 * Kotlin -> Dart: "onStatus" {status, socksPort?, error?} mỗi khi Tor đổi
 * trạng thái. status là "STARTING", "ON" (đã dựng xong mạch đầu tiên, dùng
 * được), "STOPPING", "OFF" hoặc "ERROR".
 *
 * Tin trạng thái của TorService đến qua LocalBroadcastManager (chỉ trong
 * Haha, app khác không gửi giả được). Mọi việc chạy trên luồng chính, trừ
 * việc xoá file.
 */
class HahaTorChannel(
    private val context: Context,
    messenger: BinaryMessenger,
) : MethodChannel.MethodCallHandler {

    private val channel = MethodChannel(messenger, CHANNEL_NAME)
    private val main = Handler(Looper.getMainLooper())
    private val worker: ExecutorService = Executors.newSingleThreadExecutor()

    private var service: TorService? = null
    private var bound = false
    private var receiverRegistered = false

    /** Trạng thái báo cho Dart, theo hằng số của TorService. */
    private var status: String = TorService.STATUS_OFF

    /**
     * Trạng thái thật của TorService (kể cả sau khi Haha bỏ kết nối), để
     * deleteData chờ Tor dừng hẳn trước khi xoá file.
     */
    @Volatile
    private var serviceStatus: String = TorService.STATUS_OFF

    /**
     * Vừa kết nối lại sau khi dừng: tin STOPPING/OFF muộn của lần chạy trước
     * bị bỏ qua cho tới khi TorService mới báo STARTING.
     */
    private var waitingForFreshStart = false

    /** Số lần hỏi lại cổng SOCKS khi đã "ON" mà chưa biết cổng. */
    private var portRetries = 0

    private val connection = object : ServiceConnection {
        override fun onServiceConnected(name: ComponentName?, binder: IBinder?) {
            service = (binder as? TorService.LocalBinder)?.service
            report()
        }

        override fun onServiceDisconnected(name: ComponentName?) {
            // TorService chết bất ngờ (tiến trình vẫn sống): Dart thử lại.
            service = null
            unbind()
            status = STATUS_ERROR
            report(error = "disconnected")
        }
    }

    private val receiver = object : BroadcastReceiver() {
        override fun onReceive(c: Context?, intent: Intent?) {
            if (intent == null) return
            if (intent.action == TorService.ACTION_STATUS) {
                intent.getStringExtra(TorService.EXTRA_STATUS)?.let { serviceStatus = it }
            }
            if (!bound) return
            when (intent.action) {
                TorService.ACTION_STATUS -> {
                    val next = intent.getStringExtra(TorService.EXTRA_STATUS) ?: return
                    if (waitingForFreshStart) {
                        if (next != TorService.STATUS_STARTING) return
                        waitingForFreshStart = false
                    }
                    status = next
                    portRetries = 0
                    report()
                }
                TorService.ACTION_ERROR -> {
                    // Luồng Tor đã dừng vì lỗi: bỏ kết nối để lần thử sau
                    // khởi động lại từ đầu.
                    val text = intent.getStringExtra(Intent.EXTRA_TEXT) ?: "error"
                    unbind()
                    status = STATUS_ERROR
                    report(error = text.take(MAX_ERROR_LENGTH))
                }
            }
        }
    }

    init {
        channel.setMethodCallHandler(this)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "start" -> {
                if (!start()) {
                    result.error("failed", "Không mở được Tor", null)
                    return
                }
                result.success(snapshot())
            }
            "status" -> result.success(snapshot())
            "stop" -> {
                stop()
                result.success(null)
            }
            "deleteData" -> {
                stop()
                worker.execute {
                    // Chờ Tor dừng hẳn (tối đa vài giây) rồi mới xoá file của nó.
                    var waited = 0L
                    while (serviceStatus != TorService.STATUS_OFF && waited < DELETE_WAIT_MS) {
                        Thread.sleep(100)
                        waited += 100
                    }
                    val ok = deleteTorFiles()
                    main.post {
                        if (ok) result.success(null) else result.error("storage", "delete", null)
                    }
                }
            }
            else -> result.notImplemented()
        }
    }

    private fun start(): Boolean {
        registerReceiver()
        if (bound) return true
        status = TorService.STATUS_STARTING
        serviceStatus = TorService.STATUS_STARTING
        waitingForFreshStart = true
        portRetries = 0
        val intent = Intent(context, TorService::class.java)
        bound = try {
            context.bindService(intent, connection, Context.BIND_AUTO_CREATE)
        } catch (e: SecurityException) {
            false
        }
        if (!bound) {
            status = TorService.STATUS_OFF
            serviceStatus = TorService.STATUS_OFF
            waitingForFreshStart = false
            try {
                context.unbindService(connection)
            } catch (e: IllegalArgumentException) {
                // Chưa kết nối.
            }
        }
        return bound
    }

    private fun stop() {
        unbind()
        // Phòng khi TorService được bật bằng startService ở đâu đó.
        try {
            context.stopService(Intent(context, TorService::class.java))
        } catch (e: RuntimeException) {
            // Không chạy.
        }
        status = TorService.STATUS_OFF
        report()
    }

    private fun unbind() {
        main.removeCallbacksAndMessages(PORT_TOKEN)
        service = null
        if (!bound) return
        bound = false
        try {
            context.unbindService(connection)
        } catch (e: IllegalArgumentException) {
            // Đã bỏ kết nối.
        }
    }

    private fun registerReceiver() {
        if (receiverRegistered) return
        val filter = IntentFilter().apply {
            addAction(TorService.ACTION_STATUS)
            addAction(TorService.ACTION_ERROR)
        }
        LocalBroadcastManager.getInstance(context).registerReceiver(receiver, filter)
        receiverRegistered = true
    }

    /** Cổng SOCKS của Tor trên 127.0.0.1, hoặc null khi chưa biết. */
    private fun socksPort(): Int? {
        val port = service?.socksPort ?: return null
        return if (port in 1..65535) port else null
    }

    private fun snapshot(): Map<String, Any?> = mapOf(
        "status" to status,
        "socksPort" to if (status == TorService.STATUS_ON) socksPort() else null,
    )

    private fun report(error: String? = null) {
        val payload = snapshot().toMutableMap()
        if (error != null) payload["error"] = error
        // "ON" mà chưa biết cổng (hiếm): hỏi lại một lúc sau.
        if (status == TorService.STATUS_ON && payload["socksPort"] == null &&
            portRetries < MAX_PORT_RETRIES
        ) {
            portRetries++
            main.postAtTime({ if (bound) report() }, PORT_TOKEN, SystemClock.uptimeMillis() + 500)
        }
        try {
            channel.invokeMethod("onStatus", payload)
        } catch (e: RuntimeException) {
            // Dart chưa sẵn sàng: Dart hỏi lại bằng "status".
        }
    }

    /**
     * Xoá nội dung thư mục dữ liệu (app_TorService: torrc, khoá, danh sách nút)
     * và bộ nhớ đệm của Tor. Giữ lại hai thư mục rỗng: TorService nhớ đường dẫn
     * của chúng và cần chúng tồn tại cho lần khởi động sau.
     */
    private fun deleteTorFiles(): Boolean {
        val dirs = listOf(
            context.getDir(TOR_DIR_NAME, Context.MODE_PRIVATE),
            File(context.cacheDir, TOR_DIR_NAME),
        )
        var ok = true
        for (dir in dirs) {
            dir.listFiles()?.forEach { child ->
                if (!child.deleteRecursively()) ok = false
            }
        }
        // Tạo lại nếu đã mất.
        context.getDir(TOR_DIR_NAME, Context.MODE_PRIVATE)
        return ok
    }

    companion object {
        const val CHANNEL_NAME = "haha/tor"
        private const val STATUS_ERROR = "ERROR"
        private const val TOR_DIR_NAME = "TorService"
        private const val MAX_ERROR_LENGTH = 300
        private const val MAX_PORT_RETRIES = 20
        private const val DELETE_WAIT_MS = 5_000L
        private val PORT_TOKEN = Any()
    }
}
