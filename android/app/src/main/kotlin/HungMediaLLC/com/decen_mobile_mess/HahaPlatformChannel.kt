package HungMediaLLC.com.decen_mobile_mess

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Context
import android.content.Intent
import android.net.ConnectivityManager
import android.net.NetworkCapabilities
import android.net.Uri
import android.os.PowerManager
import android.provider.Settings
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.lang.ref.WeakReference

/**
 * Kotlin side of the MethodChannel "haha/platform". The Dart side is
 * `lib/platform/android_bridge.dart`; methods and arguments are listed in
 * docs/ARCHITECTURE.md ("Platform channel haha/platform").
 *
 * Kotlin -> Dart: "onNotificationTap" {peer} when a message notification is
 * tapped while the engine is running.
 */
class HahaPlatformChannel(
    private val context: Context,
    messenger: BinaryMessenger,
) : MethodChannel.MethodCallHandler {

    private val channel = MethodChannel(messenger, CHANNEL_NAME)

    /** The visible activity, used to open system screens in the app's task. */
    private var activity: WeakReference<Activity>? = null

    /** Peer of the tapped notification, until Dart reads or handles it. */
    private var launchPeer: String? = null

    init {
        channel.setMethodCallHandler(this)
    }

    fun attachActivity(activity: Activity) {
        this.activity = WeakReference(activity)
    }

    fun detachActivity(activity: Activity) {
        if (this.activity?.get() !== activity) return
        this.activity = null
        // A tap nobody read belonged to the closed screen: do not reopen that
        // chat on the next launch from the app icon.
        if (!activity.isChangingConfigurations) launchPeer = null
    }

    /** Notification buttons Dart did not take yet (it was still starting). */
    private val pendingActions = ArrayList<Map<String, String?>>()

    /**
     * 26/11/2026: a "Trả lời" / "Đã đọc" button ([NotificationActionReceiver]).
     * Kept for takeNotificationActions when Dart does not answer true.
     */
    fun onNotificationAction(action: String, peer: String, text: String?) {
        val args = mapOf("action" to action, "peer" to peer, "text" to text)
        android.os.Handler(android.os.Looper.getMainLooper()).post {
            channel.invokeMethod(
                "onNotificationAction",
                args,
                object : MethodChannel.Result {
                    override fun success(result: Any?) {
                        if (result != true) pendingActions.add(args)
                    }

                    override fun error(code: String, message: String?, details: Any?) {
                        pendingActions.add(args)
                    }

                    override fun notImplemented() {
                        pendingActions.add(args)
                    }
                },
            )
        }
    }

    /** Called by [MainActivity] when a message notification was tapped. */
    fun onNotificationTap(peer: String) {
        launchPeer = peer
        channel.invokeMethod(
            METHOD_NOTIFICATION_TAP,
            mapOf(ARG_PEER to peer),
            object : MethodChannel.Result {
                override fun success(result: Any?) {
                    // true: a Dart listener opened the chat, so takeLaunchPeer
                    // must not return it again. false: the app is still
                    // starting and will ask with takeLaunchPeer.
                    if (result == true && launchPeer == peer) launchPeer = null
                }

                override fun error(errorCode: String, errorMessage: String?, errorDetails: Any?) {
                    // Kept for takeLaunchPeer.
                }

                override fun notImplemented() {
                    // Kept for takeLaunchPeer.
                }
            },
        )
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "startKeepAlive" -> {
                if (KeepAliveService.start(context)) {
                    result.success(null)
                } else {
                    result.error("keep_alive_failed", "The foreground service was not allowed", null)
                }
            }
            "stopKeepAlive" -> {
                KeepAliveService.stop(context)
                result.success(null)
            }
            "isKeepAliveRunning" -> result.success(KeepAliveService.isRunning)
            "setNativeTexts" -> {
                val texts = call.arguments as? Map<*, *>
                if (texts != null) {
                    val clean = HashMap<String, String>()
                    for ((k, v) in texts) if (k is String && v is String) clean[k] = v
                    MessageNotifications.setTexts(context, clean)
                }
                result.success(null)
            }
            "takeNotificationActions" -> {
                val list = pendingActions.toList()
                pendingActions.clear()
                result.success(list)
            }
            "setSecureScreen" -> {
                // 26/11/2026: block screenshots, screen recording and the
                // Recents thumbnail (FLAG_SECURE). Kept for the next activity.
                val on = call.argument<Boolean>("on") == true
                SecureScreen.set(context, on)
                activity?.get()?.let { SecureScreen.apply(it) }
                result.success(null)
            }
            "setTransferActive" -> {
                TransferLocks.setActive(context, call.argument<Boolean>("active") == true)
                result.success(null)
            }
            "isIgnoringBatteryOptimizations" -> result.success(isIgnoringBatteryOptimizations())
            "requestIgnoreBatteryOptimizations" -> {
                openFirst(
                    Intent(
                        Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS,
                        Uri.parse("package:" + context.packageName),
                    ),
                    Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS),
                )
                result.success(null)
            }
            "openBatteryOptimizationSettings" -> {
                openFirst(
                    Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS),
                    appDetailsIntent(),
                )
                result.success(null)
            }
            "openAppNotificationSettings" -> {
                openFirst(
                    Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS)
                        .putExtra(Settings.EXTRA_APP_PACKAGE, context.packageName),
                    appDetailsIntent(),
                )
                result.success(null)
            }
            "areNotificationsEnabled" -> result.success(MessageNotifications.areEnabled(context))
            "showMessageNotification" -> {
                val peer: String? = call.argument<String>(ARG_PEER)
                if (peer.isNullOrEmpty()) {
                    result.error("bad_args", "peer is required", null)
                    return
                }
                val title: String = call.argument<String>("title") ?: ""
                val body: String = call.argument<String>("body") ?: ""
                MessageNotifications.show(
                    context,
                    peer,
                    title,
                    body,
                    replyLabel = call.argument<String>("replyLabel"),
                    replyHint = call.argument<String>("replyHint"),
                    readLabel = call.argument<String>("readLabel"),
                )
                result.success(null)
            }
            "cancelNotification" -> {
                val peer: String? = call.argument<String>(ARG_PEER)
                if (peer.isNullOrEmpty()) {
                    result.error("bad_args", "peer is required", null)
                    return
                }
                MessageNotifications.cancel(context, peer)
                result.success(null)
            }
            "cancelAllNotifications" -> {
                MessageNotifications.cancelAll(context)
                result.success(null)
            }
            "takeLaunchPeer" -> {
                val peer = launchPeer
                launchPeer = null
                result.success(peer)
            }
            "isNetworkAvailable" -> result.success(isNetworkAvailable())
            // Module 9: tên và biểu tượng trên màn hình chính.
            "getAppIcon" -> result.success(AppIcons.current(context))
            "setAppIcon" -> {
                val entry = call.argument<String>("entry")
                if (entry != null && AppIcons.set(context, entry)) {
                    activity?.get()?.let { AppIcons.applyTaskDescription(it) }
                    result.success(null)
                } else {
                    result.error("bad_icon", "Unknown app icon", null)
                }
            }
            else -> result.notImplemented()
        }
    }

    private fun isIgnoringBatteryOptimizations(): Boolean {
        val power = context.getSystemService(PowerManager::class.java) ?: return false
        return power.isIgnoringBatteryOptimizations(context.packageName)
    }

    /** True when the active network has Internet access that Android validated. */
    private fun isNetworkAvailable(): Boolean {
        return try {
            val connectivity = context.getSystemService(ConnectivityManager::class.java)
                ?: return false
            val network = connectivity.activeNetwork ?: return false
            val caps = connectivity.getNetworkCapabilities(network) ?: return false
            caps.hasCapability(NetworkCapabilities.NET_CAPABILITY_INTERNET) &&
                caps.hasCapability(NetworkCapabilities.NET_CAPABILITY_VALIDATED)
        } catch (e: SecurityException) {
            false
        }
    }

    private fun appDetailsIntent(): Intent =
        Intent(
            Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
            Uri.parse("package:" + context.packageName),
        )

    /** Starts the first intent this phone can handle. Returns false if none. */
    private fun openFirst(vararg intents: Intent): Boolean {
        val host = activity?.get()?.takeIf { !it.isFinishing && !it.isDestroyed }
        for (intent in intents) {
            try {
                if (host != null) {
                    host.startActivity(intent)
                } else {
                    // Starting from the Application context needs a new task.
                    context.startActivity(intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
                }
                return true
            } catch (e: ActivityNotFoundException) {
                // Try the next one.
            } catch (e: SecurityException) {
                // Try the next one.
            }
        }
        return false
    }

    companion object {
        const val CHANNEL_NAME = "haha/platform"
        private const val METHOD_NOTIFICATION_TAP = "onNotificationTap"
        private const val ARG_PEER = "peer"
    }
}
