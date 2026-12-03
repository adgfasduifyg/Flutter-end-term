package HungMediaLLC.com.decen_mobile_mess

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.ClipData
import android.content.ContentResolver
import android.content.ContentValues
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.Environment
import android.os.Handler
import android.os.Looper
import android.os.ext.SdkExtensions
import android.provider.MediaStore
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileOutputStream
import java.io.IOException
import java.lang.ref.WeakReference
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors

/**
 * Phía Kotlin của kênh "haha/qr" (module 3: mã QR). Phía Dart là
 * `lib/platform/android_qr_platform.dart`.
 *
 * Dart -> Kotlin:
 *   pickImage                        -> {path} (bản sao của ảnh trong cache) hoặc null
 *   saveImage {bytes, fileName}      -> {location} (lưu vào Pictures/Haha)
 *   shareImage {bytes, fileName, text}
 *   takeLaunchLink                   -> link haha:// đã mở app, hoặc null
 *   deleteAll                        -> {deleted} (xoá khẩn cấp)
 * Kotlin -> Dart: "onLink" {link} khi một link haha:// mở Haha lúc app đang
 * chạy. Dart trả true nếu đã nhận; nếu không, link được giữ cho takeLaunchLink.
 * Mã lỗi: no_activity, busy, unreadable, too_large, storage, bad_args, failed.
 *
 * Việc đọc/ghi file chạy trên một luồng nền; kết quả gửi về Dart trên luồng
 * chính (MethodChannel yêu cầu vậy).
 *
 * Quét mã bằng camera và đọc mã trong ảnh do plugin mobile_scanner làm (ML
 * Kit chạy trên máy); kênh này chỉ chọn ảnh, lưu ảnh, chia sẻ và nhận link.
 */
class HahaQrChannel(
    private val context: Context,
    messenger: BinaryMessenger,
) : MethodChannel.MethodCallHandler {

    private val channel = MethodChannel(messenger, CHANNEL_NAME)
    private val main = Handler(Looper.getMainLooper())
    private val worker: ExecutorService = Executors.newSingleThreadExecutor()

    /** Màn hình đang hiện, cần để mở trình chọn ảnh và bảng chia sẻ. */
    private var activity: WeakReference<Activity>? = null

    /** Lệnh pickImage đang chờ người dùng chọn ảnh (một lúc một lệnh). */
    private var pendingPick: MethodChannel.Result? = null

    /** Link haha:// đã mở app, cho tới khi Dart đọc hoặc nhận được. */
    private var launchLink: String? = null

    init {
        channel.setMethodCallHandler(this)
        // Bản sao ảnh để đọc mã chỉ sống trong một lần đọc: bản nào còn lại
        // (app bị tắt giữa chừng) thì xoá khi process mới bắt đầu.
        worker.execute { clearCacheDir(SCAN_DIR) }
    }

    fun attachActivity(activity: Activity) {
        this.activity = WeakReference(activity)
    }

    fun detachActivity(activity: Activity) {
        if (this.activity?.get() !== activity) return
        this.activity = null
        if (!activity.isChangingConfigurations) {
            // Đóng hẳn màn hình: không còn ai nhận ảnh được chọn, và link chưa
            // ai đọc thuộc về màn hình đã đóng (không mở lại ở lần sau).
            pendingPick?.success(null)
            pendingPick = null
            launchLink = null
        }
    }

    // -------------------------------------------------------------------------
    // Link haha://
    // -------------------------------------------------------------------------

    /** Gọi từ [MainActivity] khi một link haha:// mở app. */
    fun onLink(link: String) {
        launchLink = link
        channel.invokeMethod(
            METHOD_LINK,
            mapOf(ARG_LINK to link),
            object : MethodChannel.Result {
                override fun success(result: Any?) {
                    // true: Dart đã xử lý, takeLaunchLink không trả lại nữa.
                    // false: app còn đang khởi động, sẽ hỏi bằng takeLaunchLink.
                    if (result == true && launchLink == link) launchLink = null
                }

                override fun error(errorCode: String, errorMessage: String?, errorDetails: Any?) {
                    // Giữ cho takeLaunchLink.
                }

                override fun notImplemented() {
                    // Giữ cho takeLaunchLink.
                }
            },
        )
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "pickImage" -> pickImage(result)
            "saveImage" -> saveImage(call, result)
            "shareImage" -> shareImage(call, result)
            "takeLaunchLink" -> {
                val link = launchLink
                launchLink = null
                result.success(link)
            }
            "deleteAll" -> deleteAll(result)
            else -> result.notImplemented()
        }
    }

    // -------------------------------------------------------------------------
    // Chọn ảnh mã QR từ thư viện
    // -------------------------------------------------------------------------

    /**
     * Mở trình chọn ảnh của Android. Không cần quyền đọc ảnh: người dùng chọn
     * ảnh nào thì app chỉ đọc được ảnh đó.
     *
     * Ưu tiên trình chọn ảnh mới (Photo Picker, có sẵn từ Android 13 và trên
     * Android 11-12 qua bản cập nhật hệ thống của Google Play); máy không có
     * thì dùng trình chọn tài liệu, rồi GET_CONTENT.
     */
    private fun pickImage(result: MethodChannel.Result) {
        if (pendingPick != null) {
            result.error("busy", "An image picker is already open", null)
            return
        }
        val host = activity?.get()?.takeIf { !it.isFinishing && !it.isDestroyed }
        if (host == null) {
            result.error("no_activity", "No visible screen", null)
            return
        }
        val intents = mutableListOf<Intent>()
        if (isPhotoPickerAvailable()) {
            intents.add(Intent(ACTION_PICK_IMAGES).setType("image/*"))
        }
        intents.add(
            Intent(Intent.ACTION_OPEN_DOCUMENT)
                .addCategory(Intent.CATEGORY_OPENABLE)
                .setType("image/*"),
        )
        intents.add(
            Intent(Intent.ACTION_GET_CONTENT)
                .addCategory(Intent.CATEGORY_OPENABLE)
                .setType("image/*"),
        )
        for (intent in intents) {
            try {
                host.startActivityForResult(intent, REQUEST_PICK_IMAGE)
                pendingPick = result
                return
            } catch (e: ActivityNotFoundException) {
                // Thử cách tiếp theo.
            }
        }
        result.error("failed", "No image picker on this phone", null)
    }

    private fun isPhotoPickerAvailable(): Boolean {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) return true
        return try {
            SdkExtensions.getExtensionVersion(Build.VERSION_CODES.R) >= 2
        } catch (e: Exception) {
            false
        }
    }

    /** Gọi từ [MainActivity.onActivityResult]. Trả về true nếu là kết quả chọn ảnh. */
    fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?): Boolean {
        if (requestCode != REQUEST_PICK_IMAGE) return false
        val result = pendingPick ?: return true
        pendingPick = null
        val uri = data?.data
        if (resultCode != Activity.RESULT_OK || uri == null) {
            result.success(null) // Người dùng bấm quay lại.
            return true
        }
        // Chép ảnh vào cache để ML Kit đọc từ một file thường. Quyền đọc tạm
        // thời vẫn còn vì màn hình đang mở.
        worker.execute {
            try {
                val copy = copyToCache(uri)
                reply(result) { success(mapOf("path" to copy.absolutePath)) }
            } catch (e: TooLargeException) {
                reply(result) { error("too_large", "The image is too large", null) }
            } catch (e: Exception) {
                reply(result) { error("unreadable", e.javaClass.simpleName, null) }
            }
        }
        return true
    }

    /** Chép ảnh [uri] vào cache/qr_scan, tối đa [MAX_IMAGE_BYTES]. */
    private fun copyToCache(uri: Uri): File {
        val dir = cacheDir(SCAN_DIR)
        if (!dir.isDirectory && !dir.mkdirs()) throw IOException("Cannot create $SCAN_DIR")
        val copy = File(dir, "scan-${System.nanoTime()}.img")
        try {
            val input = context.contentResolver.openInputStream(uri)
                ?: throw IOException("No stream")
            input.use { source ->
                FileOutputStream(copy).use { target ->
                    val buffer = ByteArray(64 * 1024)
                    var total = 0L
                    while (true) {
                        val read = source.read(buffer)
                        if (read < 0) break
                        total += read
                        if (total > MAX_IMAGE_BYTES) throw TooLargeException()
                        target.write(buffer, 0, read)
                    }
                }
            }
            return copy
        } catch (e: Exception) {
            copy.delete()
            throw e
        }
    }

    // -------------------------------------------------------------------------
    // "Lưu ảnh": Pictures/Haha
    // -------------------------------------------------------------------------

    /**
     * Lưu ảnh PNG Dart đã vẽ vào Pictures/Haha qua MediaStore. Android 10+
     * không cần quyền bộ nhớ để thêm ảnh của chính app. Ảnh chỉ hiện ra trong
     * thư viện (IS_PENDING = 0) khi đã ghi xong; lỗi giữa chừng thì xoá.
     */
    private fun saveImage(call: MethodCall, result: MethodChannel.Result) {
        val bytes = call.argument<ByteArray>(ARG_BYTES)
        val fileName = safeFileName(call.argument<String>(ARG_FILE_NAME))
        if (bytes == null || bytes.isEmpty() || bytes.size > MAX_IMAGE_BYTES) {
            result.error("bad_args", "Missing or invalid image", null)
            return
        }
        worker.execute {
            val resolver = context.contentResolver
            var target: Uri? = null
            try {
                val values = ContentValues().apply {
                    put(MediaStore.MediaColumns.DISPLAY_NAME, fileName)
                    put(MediaStore.MediaColumns.MIME_TYPE, PNG)
                    put(MediaStore.MediaColumns.RELATIVE_PATH, "${Environment.DIRECTORY_PICTURES}/$FOLDER")
                    put(MediaStore.MediaColumns.IS_PENDING, 1)
                }
                target = resolver.insert(MediaStore.Images.Media.EXTERNAL_CONTENT_URI, values)
                    ?: throw IOException("MediaStore refused the image")
                val output = resolver.openOutputStream(target) ?: throw IOException("No output stream")
                output.use { it.write(bytes) }
                val done = ContentValues().apply { put(MediaStore.MediaColumns.IS_PENDING, 0) }
                resolver.update(target, done, null, null)
                val savedName = displayNameOf(target) ?: fileName
                reply(result) {
                    success(mapOf("location" to "${Environment.DIRECTORY_PICTURES}/$FOLDER/$savedName"))
                }
            } catch (e: Exception) {
                target?.let {
                    try {
                        resolver.delete(it, null, null)
                    } catch (ignored: Exception) {
                        // MediaStore tự dọn ảnh IS_PENDING sau một thời gian.
                    }
                }
                reply(result) { error("storage", e.javaClass.simpleName, null) }
            }
        }
    }

    private fun displayNameOf(uri: Uri): String? = try {
        context.contentResolver.query(
            uri,
            arrayOf(MediaStore.MediaColumns.DISPLAY_NAME),
            null,
            null,
            null,
        )?.use { cursor -> if (cursor.moveToFirst()) cursor.getString(0) else null }
    } catch (e: Exception) {
        null
    }

    // -------------------------------------------------------------------------
    // "Chia sẻ": bảng chia sẻ của Android
    // -------------------------------------------------------------------------

    /**
     * Ghi ảnh vào cache/qr_share (chỉ giữ ảnh mới nhất) rồi mở bảng chia sẻ.
     * App nhận đọc ảnh qua [HahaQrShareProvider] với quyền đọc tạm thời của
     * riêng lần chia sẻ này; thư mục cache không lộ ra ngoài.
     */
    private fun shareImage(call: MethodCall, result: MethodChannel.Result) {
        val bytes = call.argument<ByteArray>(ARG_BYTES)
        val fileName = safeFileName(call.argument<String>(ARG_FILE_NAME))
        val text = call.argument<String>("text") ?: ""
        if (bytes == null || bytes.isEmpty() || bytes.size > MAX_IMAGE_BYTES) {
            result.error("bad_args", "Missing or invalid image", null)
            return
        }
        if (activity?.get()?.takeIf { !it.isFinishing && !it.isDestroyed } == null) {
            result.error("no_activity", "No visible screen", null)
            return
        }
        worker.execute {
            val file: File
            try {
                clearCacheDir(HahaQrShareProvider.SHARE_DIR)
                val dir = cacheDir(HahaQrShareProvider.SHARE_DIR)
                if (!dir.isDirectory && !dir.mkdirs()) throw IOException("Cannot create share dir")
                file = File(dir, fileName)
                FileOutputStream(file).use { it.write(bytes) }
            } catch (e: Exception) {
                reply(result) { error("storage", e.javaClass.simpleName, null) }
                return@execute
            }
            main.post {
                val host = activity?.get()?.takeIf { !it.isFinishing && !it.isDestroyed }
                if (host == null) {
                    result.error("no_activity", "No visible screen", null)
                    return@post
                }
                val uri = HahaQrShareProvider.uriFor(context, file.name)
                val send = Intent(Intent.ACTION_SEND)
                    .setType(PNG)
                    .putExtra(Intent.EXTRA_STREAM, uri)
                    .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                if (text.isNotEmpty()) send.putExtra(Intent.EXTRA_TEXT, text)
                // ClipData: bảng chia sẻ hiện ảnh xem trước và quyền đọc đi
                // theo tới app được chọn.
                send.clipData = ClipData.newRawUri(null, uri)
                try {
                    host.startActivity(Intent.createChooser(send, "Chia sẻ mã QR"))
                    result.success(null)
                } catch (e: ActivityNotFoundException) {
                    result.error("failed", "No app can share images", null)
                }
            }
        }
    }

    // -------------------------------------------------------------------------
    // Xoá khẩn cấp
    // -------------------------------------------------------------------------

    /**
     * Xoá mọi ảnh Haha đã lưu trong Pictures/Haha (kể cả ảnh đang ghi dở và
     * ảnh trong thùng rác), xoá thư mục nếu đã trống, rồi xoá các file tạm
     * (ảnh vừa chia sẻ, bản sao ảnh vừa quét).
     *
     * Từ Android 11, app không có quyền đọc ảnh chỉ thấy và chỉ xoá được ảnh
     * do chính nó tạo, không cần hỏi người dùng; ảnh của app khác trong thư
     * mục này không bị đụng tới. Chạy ở luồng riêng (không xếp hàng sau việc
     * khác) vì xoá khẩn cấp phải xong nhanh.
     */
    private fun deleteAll(result: MethodChannel.Result) {
        Thread {
            var firstError: Exception? = null
            var deleted = 0
            try {
                val folder = "${Environment.DIRECTORY_PICTURES}/$FOLDER/"
                val query = Bundle().apply {
                    putString(
                        ContentResolver.QUERY_ARG_SQL_SELECTION,
                        "${MediaStore.MediaColumns.RELATIVE_PATH} LIKE ?",
                    )
                    putStringArray(ContentResolver.QUERY_ARG_SQL_SELECTION_ARGS, arrayOf("$folder%"))
                    putInt(MediaStore.QUERY_ARG_MATCH_PENDING, MediaStore.MATCH_INCLUDE)
                    putInt(MediaStore.QUERY_ARG_MATCH_TRASHED, MediaStore.MATCH_INCLUDE)
                }
                deleted = context.contentResolver.delete(MediaStore.Images.Media.EXTERNAL_CONTENT_URI, query)
                removeEmptyPicturesFolder()
            } catch (e: Exception) {
                firstError = e
            }
            try {
                clearCacheDir(HahaQrShareProvider.SHARE_DIR)
                clearCacheDir(SCAN_DIR)
            } catch (e: Exception) {
                if (firstError == null) firstError = e
            }
            val error = firstError
            if (error == null) {
                reply(result) { success(mapOf("deleted" to deleted)) }
            } else {
                reply(result) { error("storage", error.javaClass.simpleName, null) }
            }
        }.start()
    }

    /** Xoá thư mục Pictures/Haha khi đã trống, để không còn dấu vết tên app. */
    private fun removeEmptyPicturesFolder() {
        try {
            @Suppress("DEPRECATION") // Chỉ dùng để biết đường dẫn, không đọc file nào.
            val pictures = Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_PICTURES)
            val dir = File(pictures, FOLDER)
            if (dir.isDirectory && dir.list().isNullOrEmpty()) dir.delete()
        } catch (e: Exception) {
            // Thư mục trống không chứa dữ liệu nào.
        }
    }

    // -------------------------------------------------------------------------
    // Tiện ích
    // -------------------------------------------------------------------------

    private fun cacheDir(name: String): File = File(context.cacheDir, name)

    /** Xoá mọi file trong cache/[name] (thư mục chỉ chứa file, không có thư mục con). */
    private fun clearCacheDir(name: String) {
        val dir = cacheDir(name)
        dir.listFiles()?.forEach { it.delete() }
    }

    /**
     * Tên file an toàn cho MediaStore và cho [HahaQrShareProvider]: chỉ chữ
     * cái, số, ".", "-", "_", kết thúc bằng ".png". Tên lạ thì dùng tên mặc định.
     */
    private fun safeFileName(name: String?): String {
        val trimmed = name?.trim().orEmpty()
        return if (HahaQrShareProvider.NAME_PATTERN.matches(trimmed)) trimmed else DEFAULT_FILE_NAME
    }

    /** Trả kết quả về Dart trên luồng chính. */
    private fun reply(result: MethodChannel.Result, block: MethodChannel.Result.() -> Unit) {
        main.post { result.block() }
    }

    private class TooLargeException : IOException("Image too large")

    companion object {
        const val CHANNEL_NAME = "haha/qr"

        /** Scheme của link trong mã QR (xem `ContactLink` phía Dart). */
        const val LINK_SCHEME = "haha"

        /** Link dài hơn chừng này không phải của Haha (link thật dài 78 ký tự). */
        const val MAX_LINK_LENGTH = 2000

        private const val METHOD_LINK = "onLink"
        private const val ARG_LINK = "link"
        private const val ARG_BYTES = "bytes"
        private const val ARG_FILE_NAME = "fileName"
        private const val REQUEST_PICK_IMAGE = 4816
        private const val FOLDER = "Haha"
        private const val SCAN_DIR = "qr_scan"
        private const val PNG = "image/png"
        private const val DEFAULT_FILE_NAME = "Haha-QR.png"

        /**
         * MediaStore.ACTION_PICK_IMAGES (hằng số của Android 13). Viết thẳng
         * chuỗi vì trên Android 11-12 trình chọn ảnh này cũng có (qua bản cập
         * nhật hệ thống), xem [isPhotoPickerAvailable].
         */
        private const val ACTION_PICK_IMAGES = "android.provider.action.PICK_IMAGES"

        /** Ảnh mã QR lớn hơn 40 MB là bất thường: không đọc, không lưu. */
        private const val MAX_IMAGE_BYTES = 40L * 1024 * 1024
    }
}
