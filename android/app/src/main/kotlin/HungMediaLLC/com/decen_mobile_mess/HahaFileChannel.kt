package HungMediaLLC.com.decen_mobile_mess

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.ContentResolver
import android.content.ContentValues
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Bundle
import android.os.Environment
import android.os.Handler
import android.os.Looper
import android.os.SystemClock
import android.provider.MediaStore
import android.provider.OpenableColumns
import android.webkit.MimeTypeMap
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.BufferedInputStream
import java.io.BufferedOutputStream
import java.io.ByteArrayOutputStream
import java.io.File
import java.io.FileInputStream
import java.io.FileNotFoundException
import java.io.FileOutputStream
import java.io.IOException
import java.io.InputStream
import java.io.OutputStream
import java.lang.ref.WeakReference
import java.util.concurrent.ConcurrentHashMap
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors
import java.util.concurrent.atomic.AtomicBoolean

/**
 * Phía Kotlin của kênh "haha/files" (module 2: chia sẻ file qua easysend.co).
 * Phía Dart là `lib/platform/android_file_platform.dart`.
 *
 * Dart -> Kotlin:
 *   pickFile                                     -> {uri, name, size, mime} hoặc null
 *   encrypt {task, source, blobPath, key, salt, noncePrefix, maxSize}
 *                                                -> {sha256, blobSize, plainSize}
 *   saveToDownloads {task, blobPath, key, fileName, mimeType} -> {location}
 *   decryptToMemory {task, blobPath, key, maxSize} -> byte[] (xem trước ảnh)
 *   decryptToFile {task, blobPath, key, outPath} -> null (26/11/2026: video and
 *     audio playback; outPath is in the app's private cache, deleted by Dart
 *     when the player closes, at start and by the panic wipe)
 *   deleteSavedFiles                             -> {deleted} (xoá khẩn cấp)
 *   cancel {task}
 * Kotlin -> Dart: "progress" {task, fraction} trong lúc mã hoá / lưu.
 * Mã lỗi: too_large, unreadable, bad_blob, storage, cancelled, busy,
 * no_activity, bad_args, failed.
 *
 * Quy tắc bảo mật:
 * - Kotlin chỉ nhận KHOÁ FILE (32 byte) do Dart tính; khoá riêng tư Nostr
 *   không bao giờ sang đây.
 * - File gốc chỉ được đọc để mã hoá; không có bản sao chưa mã hoá nào nằm
 *   trong bộ nhớ của app.
 * - Khi lưu về máy, file trong Download chỉ hiện ra (IS_PENDING = 0) sau khi
 *   MỌI đoạn đã giải mã và kiểm tra tag đúng; lỗi giữa chừng thì xoá hẳn.
 * - Xem trước ảnh: giải mã vào bộ nhớ RAM rồi trả byte về Dart, không ghi
 *   bản rõ nào ra đĩa.
 *
 * Việc nặng (đọc, mã hoá, giải mã, ghi) chạy trên luồng nền; kết quả và tiến
 * độ được gửi về Dart trên luồng chính (MethodChannel yêu cầu vậy).
 */
class HahaFileChannel(
    private val context: Context,
    messenger: BinaryMessenger,
) : MethodChannel.MethodCallHandler {

    private val channel = MethodChannel(messenger, CHANNEL_NAME)
    private val main = Handler(Looper.getMainLooper())

    /**
     * Hai luồng: Dart chỉ mã hoá một file mỗi lần, nhưng người dùng có thể
     * bấm "Lưu file về máy" cùng lúc đó.
     */
    private val workers: ExecutorService = Executors.newFixedThreadPool(2)

    /**
     * Luồng riêng cho xem trước ảnh (file nhỏ), để ảnh hiện ngay cả khi một
     * file lớn đang được mã hoá hoặc lưu.
     */
    private val previewWorker: ExecutorService = Executors.newSingleThreadExecutor()

    /** Cờ huỷ của các việc đang chạy, theo mã việc Dart đặt. */
    private val cancelFlags = ConcurrentHashMap<String, AtomicBoolean>()

    /** Màn hình đang hiện, cần để mở trình chọn file của hệ thống. */
    private var activity: WeakReference<Activity>? = null

    /** Lệnh pickFile đang chờ người dùng chọn (chỉ một lúc một lệnh). */
    private var pendingPick: MethodChannel.Result? = null

    init {
        channel.setMethodCallHandler(this)
        // Quyền đọc lâu dài chỉ cần trong lúc chờ mã hoá (xem [pickFile]).
        // Process mới bắt đầu thì không còn bản nháp nào giữ file gốc (Dart
        // chỉ nhớ file gốc trong bộ nhớ), nên trả lại hết các quyền cũ.
        releaseAllPersistedReads()
    }

    fun attachActivity(activity: Activity) {
        this.activity = WeakReference(activity)
    }

    fun detachActivity(activity: Activity) {
        if (this.activity?.get() !== activity) return
        this.activity = null
        // Xoay màn hình: kết quả chọn file sẽ về màn hình mới, vẫn chờ.
        // Đóng hẳn: không còn ai nhận kết quả, coi như người dùng không chọn.
        if (!activity.isChangingConfigurations) {
            pendingPick?.success(null)
            pendingPick = null
        }
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "pickFile" -> pickFile(result)
            "encrypt" -> encrypt(call, result)
            "saveToDownloads" -> saveToDownloads(call, result)
            "decryptToMemory" -> decryptToMemory(call, result)
            "decryptToFile" -> decryptToFile(call, result)
            "deleteSavedFiles" -> deleteSavedFiles(result)
            "cancel" -> {
                call.argument<String>(ARG_TASK)?.let { cancelFlags[it]?.set(true) }
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    // -------------------------------------------------------------------------
    // Chọn file
    // -------------------------------------------------------------------------

    /**
     * Mở trình chọn file của Android (Storage Access Framework). Không cần
     * quyền đọc bộ nhớ: người dùng chọn file nào thì app chỉ đọc được file đó.
     */
    private fun pickFile(result: MethodChannel.Result) {
        if (pendingPick != null) {
            result.error("busy", "A file picker is already open", null)
            return
        }
        val host = activity?.get()?.takeIf { !it.isFinishing && !it.isDestroyed }
        if (host == null) {
            result.error("no_activity", "No visible screen", null)
            return
        }
        val openDocument = Intent(Intent.ACTION_OPEN_DOCUMENT)
            .addCategory(Intent.CATEGORY_OPENABLE)
            .setType("*/*")
        // Máy không có trình chọn tài liệu (hiếm): dùng GET_CONTENT.
        val getContent = Intent(Intent.ACTION_GET_CONTENT)
            .addCategory(Intent.CATEGORY_OPENABLE)
            .setType("*/*")
        for (intent in listOf(openDocument, getContent)) {
            try {
                host.startActivityForResult(intent, REQUEST_PICK_FILE)
                pendingPick = result
                return
            } catch (e: ActivityNotFoundException) {
                // Thử cách tiếp theo.
            }
        }
        result.error("failed", "No file picker on this phone", null)
    }

    /** Gọi từ [MainActivity.onActivityResult]. Trả về true nếu là kết quả chọn file. */
    fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?): Boolean {
        if (requestCode != REQUEST_PICK_FILE) return false
        val result = pendingPick ?: return true
        pendingPick = null
        val uri = data?.data
        if (resultCode != Activity.RESULT_OK || uri == null) {
            result.success(null) // Người dùng bấm quay lại.
            return true
        }
        // Giữ quyền đọc cho tới khi mã hoá xong, kể cả khi người dùng đóng
        // màn hình trong lúc file còn xếp hàng (quyền tạm thời sẽ mất theo
        // màn hình). Không phải nguồn nào cũng cho giữ: khi đó dùng quyền tạm.
        try {
            context.contentResolver.takePersistableUriPermission(
                uri,
                Intent.FLAG_GRANT_READ_URI_PERMISSION,
            )
        } catch (e: SecurityException) {
            // Quyền tạm thời vẫn đủ trong lúc màn hình còn mở.
        }
        // Đọc tên và kích thước có thể chậm (file trên mạng): làm ở luồng nền.
        workers.execute {
            val info = try {
                describe(uri)
            } catch (e: Exception) {
                null
            }
            main.post {
                if (info == null) {
                    result.error("unreadable", "Cannot read the picked file", null)
                } else {
                    result.success(info)
                }
            }
        }
        return true
    }

    /** Tên, kích thước (-1 nếu không biết) và loại của file người dùng chọn. */
    private fun describe(uri: Uri): Map<String, Any> {
        var name: String? = null
        var size = -1L
        context.contentResolver.query(
            uri,
            arrayOf(OpenableColumns.DISPLAY_NAME, OpenableColumns.SIZE),
            null,
            null,
            null,
        )?.use { cursor ->
            if (cursor.moveToFirst()) {
                val nameIndex = cursor.getColumnIndex(OpenableColumns.DISPLAY_NAME)
                val sizeIndex = cursor.getColumnIndex(OpenableColumns.SIZE)
                if (nameIndex >= 0 && !cursor.isNull(nameIndex)) name = cursor.getString(nameIndex)
                if (sizeIndex >= 0 && !cursor.isNull(sizeIndex)) size = cursor.getLong(sizeIndex)
            }
        }
        return mapOf(
            "uri" to uri.toString(),
            // Dart làm sạch tên lần nữa (bỏ ký tự điều khiển, dấu "/"...).
            "name" to (name ?: uri.lastPathSegment ?: "tep"),
            "size" to size,
            "mime" to (context.contentResolver.getType(uri) ?: "application/octet-stream"),
        )
    }

    // -------------------------------------------------------------------------
    // Mã hoá file gốc thành khối trong cache
    // -------------------------------------------------------------------------

    private fun encrypt(call: MethodCall, result: MethodChannel.Result) {
        val task = call.argument<String>(ARG_TASK)
        val source = call.argument<String>("source")
        val blobPath = call.argument<String>("blobPath")
        val key = call.argument<ByteArray>("key")
        val salt = call.argument<ByteArray>("salt")
        val noncePrefix = call.argument<ByteArray>("noncePrefix")
        val maxSize = call.argument<Number>("maxSize")?.toLong()
        if (task == null || source == null || blobPath == null || key == null || salt == null ||
            noncePrefix == null || maxSize == null
        ) {
            result.error("bad_args", "Missing argument", null)
            return
        }
        val cancelled = AtomicBoolean(false)
        cancelFlags[task] = cancelled
        workers.execute {
            val blob = File(blobPath)
            val sourceUri = Uri.parse(source)
            try {
                val input = try {
                    openSource(sourceUri)
                } catch (e: Exception) {
                    // Không mở được: file đã bị xoá, hết quyền đọc...
                    throw UnreadableException()
                }
                val total = sizeOf(sourceUri)
                val progress = ProgressSender(task)
                val encrypted = BufferedInputStream(input, IO_BUFFER).use { buffered ->
                    BufferedOutputStream(FileOutputStream(blob), IO_BUFFER).use { output ->
                        HahaFileCipher.encrypt(
                            input = ReadErrors(buffered),
                            output = output,
                            key = key,
                            salt = salt,
                            noncePrefix = noncePrefix,
                            maxPlainSize = maxSize,
                            onProgress = { done -> if (total > 0) progress.send(done.toDouble() / total) },
                            isCancelled = { cancelled.get() },
                        )
                    }
                }
                reply(result) {
                    success(
                        mapOf(
                            "sha256" to encrypted.sha256Hex,
                            "blobSize" to encrypted.blobSize,
                            "plainSize" to encrypted.plainSize,
                        ),
                    )
                }
            } catch (e: Exception) {
                // Khối dở dang không bao giờ được giữ lại.
                blob.delete()
                val code = when (e) {
                    is HahaFileCipher.TooLargeException -> "too_large"
                    is HahaFileCipher.CancelledException -> "cancelled"
                    is UnreadableException -> "unreadable"
                    is IOException -> "storage" // Ghi vào cache lỗi (đầy bộ nhớ...).
                    else -> "failed"
                }
                reply(result) { error(code, e.javaClass.simpleName, null) }
            } finally {
                cancelFlags.remove(task)
                // Mã hoá xong (hoặc lỗi): không cần đọc file gốc nữa. Gửi lại
                // sau này dùng khối trong cache.
                releasePersistedRead(sourceUri)
            }
        }
    }

    /** File gốc: content:// từ trình chọn file, hoặc đường dẫn thường. */
    private fun openSource(uri: Uri): InputStream {
        if (uri.scheme == null) return FileInputStream(File(uri.toString()))
        return context.contentResolver.openInputStream(uri)
            ?: throw FileNotFoundException("No stream")
    }

    /** Kích thước file gốc để tính phần trăm; -1 nếu không biết. */
    private fun sizeOf(uri: Uri): Long {
        if (uri.scheme == null) return File(uri.toString()).length()
        return try {
            context.contentResolver.openAssetFileDescriptor(uri, "r")?.use { it.length } ?: -1L
        } catch (e: Exception) {
            -1L
        }
    }

    // -------------------------------------------------------------------------
    // Lưu về máy: giải mã khối thẳng vào Download/Haha
    // -------------------------------------------------------------------------

    private fun saveToDownloads(call: MethodCall, result: MethodChannel.Result) {
        val task = call.argument<String>(ARG_TASK)
        val blobPath = call.argument<String>("blobPath")
        val key = call.argument<ByteArray>("key")
        val fileName = call.argument<String>("fileName")
        val mimeType = call.argument<String>("mimeType") ?: "application/octet-stream"
        if (task == null || blobPath == null || key == null || fileName.isNullOrBlank()) {
            result.error("bad_args", "Missing argument", null)
            return
        }
        val cancelled = AtomicBoolean(false)
        cancelFlags[task] = cancelled
        workers.execute {
            val resolver = context.contentResolver
            var target: Uri? = null
            try {
                val blob = File(blobPath)
                val blobSize = blob.length()
                val progress = ProgressSender(task)
                BufferedInputStream(FileInputStream(blob), IO_BUFFER).use { input ->
                    // Đọc đầu khối TRƯỚC khi tạo file trong Download: khối hỏng
                    // thì không để lại file rỗng nào.
                    val header = HahaFileCipher.readHeader(input)
                    target = insertDownload(fileName, mimeType)
                        ?: throw IOException("MediaStore refused the file")
                    val output = resolver.openOutputStream(target!!)
                        ?: throw IOException("No output stream")
                    BufferedOutputStream(output, IO_BUFFER).use { buffered ->
                        HahaFileCipher.decrypt(
                            header = header,
                            input = input,
                            output = buffered,
                            key = key,
                            onProgress = { read -> if (blobSize > 0) progress.send(read.toDouble() / blobSize) },
                            isCancelled = { cancelled.get() },
                        )
                    }
                }
                // Giải mã trọn vẹn: cho file hiện ra trong Download.
                val done = ContentValues().apply { put(MediaStore.MediaColumns.IS_PENDING, 0) }
                resolver.update(target!!, done, null, null)
                val savedName = displayNameOf(target!!) ?: fileName
                reply(result) { success(mapOf("location" to "Download/$FOLDER/$savedName")) }
            } catch (e: Exception) {
                // Không để lại file dở dang (một phần bản rõ) trong Download.
                target?.let {
                    try {
                        resolver.delete(it, null, null)
                    } catch (ignored: Exception) {
                        // MediaStore tự dọn file IS_PENDING sau một thời gian.
                    }
                }
                val code = when (e) {
                    is HahaFileCipher.BadBlobException -> "bad_blob"
                    is HahaFileCipher.CancelledException -> "cancelled"
                    is IOException -> "storage"
                    else -> "failed"
                }
                reply(result) { error(code, e.javaClass.simpleName, null) }
            } finally {
                cancelFlags.remove(task)
            }
        }
    }

    /**
     * Tạo một mục mới trong Download/Haha, ở trạng thái "đang ghi"
     * (IS_PENDING = 1: app khác chưa thấy). Android 10+ không cần quyền bộ nhớ
     * để thêm file vào Download. Trùng tên thì Android tự thêm " (1)".
     */
    private fun insertDownload(fileName: String, mimeType: String): Uri? {
        val resolver = context.contentResolver
        fun values(mime: String) = ContentValues().apply {
            put(MediaStore.MediaColumns.DISPLAY_NAME, fileName)
            put(MediaStore.MediaColumns.MIME_TYPE, mime)
            put(MediaStore.MediaColumns.RELATIVE_PATH, "${Environment.DIRECTORY_DOWNLOADS}/$FOLDER")
            put(MediaStore.MediaColumns.IS_PENDING, 1)
        }
        // Ưu tiên loại file theo đuôi tên: Android đổi/thêm đuôi khi tên và
        // loại không khớp ("a.txt" loại PDF thành "a.txt.pdf"), và loại do
        // người gửi khai có thể sai.
        val extension = fileName.substringAfterLast('.', "").lowercase()
        val byName = if (extension.isEmpty()) null else MimeTypeMap.getSingleton().getMimeTypeFromExtension(extension)
        return try {
            resolver.insert(MediaStore.Downloads.EXTERNAL_CONTENT_URI, values(byName ?: mimeType))
        } catch (e: IllegalArgumentException) {
            // Loại file lạ mà MediaStore không nhận: lưu như file nhị phân.
            resolver.insert(MediaStore.Downloads.EXTERNAL_CONTENT_URI, values("application/octet-stream"))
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
    // Xem trước ảnh: giải mã khối vào bộ nhớ, không ghi ra đĩa
    // -------------------------------------------------------------------------

    private fun decryptToMemory(call: MethodCall, result: MethodChannel.Result) {
        val task = call.argument<String>(ARG_TASK)
        val blobPath = call.argument<String>("blobPath")
        val key = call.argument<ByteArray>("key")
        val maxSize = call.argument<Number>("maxSize")?.toLong()
        if (task == null || blobPath == null || key == null || maxSize == null) {
            result.error("bad_args", "Missing argument", null)
            return
        }
        val cancelled = AtomicBoolean(false)
        cancelFlags[task] = cancelled
        previewWorker.execute {
            try {
                val plain = ByteArrayOutputStream()
                BufferedInputStream(FileInputStream(File(blobPath)), IO_BUFFER).use { input ->
                    val header = HahaFileCipher.readHeader(input)
                    HahaFileCipher.decrypt(
                        header = header,
                        input = input,
                        output = LimitedOutput(plain, maxSize),
                        key = key,
                        isCancelled = { cancelled.get() },
                    )
                }
                val bytes = plain.toByteArray()
                reply(result) { success(bytes) }
            } catch (e: Exception) {
                val code = when (e) {
                    is HahaFileCipher.TooLargeException -> "too_large"
                    is HahaFileCipher.BadBlobException -> "bad_blob"
                    is HahaFileCipher.CancelledException -> "cancelled"
                    is IOException -> "storage"
                    else -> "failed"
                }
                reply(result) { error(code, e.javaClass.simpleName, null) }
            } finally {
                cancelFlags.remove(task)
            }
        }
    }

    /**
     * Decrypts a blob into [outPath] (a file in the app's private cache) for
     * the video and audio player. A partial file is deleted on any error, so
     * a player never opens half-decrypted plain text.
     */
    private fun decryptToFile(call: MethodCall, result: MethodChannel.Result) {
        val task = call.argument<String>(ARG_TASK)
        val blobPath = call.argument<String>("blobPath")
        val key = call.argument<ByteArray>("key")
        val outPath = call.argument<String>("outPath")
        if (task == null || blobPath == null || key == null || outPath == null) {
            result.error("bad_args", "Missing argument", null)
            return
        }
        val cancelled = AtomicBoolean(false)
        cancelFlags[task] = cancelled
        workers.execute {
            val out = File(outPath)
            try {
                val blob = File(blobPath)
                val blobSize = blob.length()
                val progress = ProgressSender(task)
                out.parentFile?.mkdirs()
                BufferedInputStream(FileInputStream(blob), IO_BUFFER).use { input ->
                    val header = HahaFileCipher.readHeader(input)
                    BufferedOutputStream(FileOutputStream(out), IO_BUFFER).use { buffered ->
                        HahaFileCipher.decrypt(
                            header = header,
                            input = input,
                            output = buffered,
                            key = key,
                            onProgress = { read -> if (blobSize > 0) progress.send(read.toDouble() / blobSize) },
                            isCancelled = { cancelled.get() },
                        )
                    }
                }
                reply(result) { success(null) }
            } catch (e: Exception) {
                out.delete()
                val code = when (e) {
                    is HahaFileCipher.BadBlobException -> "bad_blob"
                    is HahaFileCipher.CancelledException -> "cancelled"
                    is IOException -> "storage"
                    else -> "failed"
                }
                reply(result) { error(code, e.javaClass.simpleName, null) }
            } finally {
                cancelFlags.remove(task)
            }
        }
    }

    /** Ghi vào [inner], ném [HahaFileCipher.TooLargeException] khi quá [limit] byte. */
    private class LimitedOutput(private val inner: OutputStream, private val limit: Long) : OutputStream() {
        private var written = 0L

        override fun write(b: Int) {
            grow(1)
            inner.write(b)
        }

        override fun write(b: ByteArray, off: Int, len: Int) {
            grow(len)
            inner.write(b, off, len)
        }

        private fun grow(more: Int) {
            written += more
            if (written > limit) throw HahaFileCipher.TooLargeException()
        }
    }

    // -------------------------------------------------------------------------
    // Xoá khẩn cấp: xoá các file đã lưu vào Download/Haha
    // -------------------------------------------------------------------------

    /**
     * Xoá mọi file Haha đã lưu trong Download/Haha (kể cả thư mục con và file
     * đang lưu dở, IS_PENDING = 1), rồi xoá thư mục Haha nếu đã trống.
     *
     * - Trước hết bật cờ huỷ của mọi việc đang chạy: một lần "Lưu file về
     *   máy" đang giải mã sẽ dừng ở đoạn kế tiếp và tự xoá file dở của nó.
     * - Từ Android 11, app không có quyền đọc bộ nhớ chỉ thấy và chỉ xoá được
     *   file do chính nó tạo qua MediaStore, không cần hỏi người dùng. File
     *   app khác chép vào thư mục này không bị đụng tới.
     * - Mặc định MediaStore bỏ qua file đang ghi dở và file trong thùng rác;
     *   hai tham số MATCH_INCLUDE để xoá cả những file đó.
     * - Việc chạy ở luồng riêng (không xếp hàng sau một lần mã hoá dài) vì
     *   xoá khẩn cấp phải xong nhanh.
     */
    private fun deleteSavedFiles(result: MethodChannel.Result) {
        for (flag in cancelFlags.values) flag.set(true)
        Thread {
            try {
                val folder = "${Environment.DIRECTORY_DOWNLOADS}/$FOLDER/"
                val query = Bundle().apply {
                    putString(
                        ContentResolver.QUERY_ARG_SQL_SELECTION,
                        "${MediaStore.MediaColumns.RELATIVE_PATH} LIKE ?",
                    )
                    // "%" ở cuối: cả file trong thư mục con của Download/Haha.
                    putStringArray(ContentResolver.QUERY_ARG_SQL_SELECTION_ARGS, arrayOf("$folder%"))
                    putInt(MediaStore.QUERY_ARG_MATCH_PENDING, MediaStore.MATCH_INCLUDE)
                    putInt(MediaStore.QUERY_ARG_MATCH_TRASHED, MediaStore.MATCH_INCLUDE)
                }
                val deleted = context.contentResolver.delete(MediaStore.Downloads.EXTERNAL_CONTENT_URI, query)
                removeEmptyFolder()
                reply(result) { success(mapOf("deleted" to deleted)) }
            } catch (e: Exception) {
                reply(result) { error("storage", e.javaClass.simpleName, null) }
            }
        }.start()
    }

    /**
     * Xoá thư mục Download/Haha khi đã trống, để không còn dấu vết tên app.
     * Không được (máy không cho, hoặc còn file app khác chép vào) thì thôi.
     */
    private fun removeEmptyFolder() {
        try {
            @Suppress("DEPRECATION") // Chỉ dùng để biết đường dẫn, không đọc file nào.
            val downloads = Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_DOWNLOADS)
            val dir = File(downloads, FOLDER)
            if (dir.isDirectory && dir.list().isNullOrEmpty()) dir.delete()
        } catch (e: Exception) {
            // Thư mục trống không chứa dữ liệu nào.
        }
    }

    // -------------------------------------------------------------------------
    // Tiện ích
    // -------------------------------------------------------------------------

    /** Trả kết quả về Dart trên luồng chính. */
    private fun reply(result: MethodChannel.Result, block: MethodChannel.Result.() -> Unit) {
        main.post { result.block() }
    }

    /**
     * Gửi tiến độ về Dart, tối đa khoảng 10 lần mỗi giây và chỉ khi phần trăm
     * đổi, để không làm nghẽn kênh khi file lớn.
     */
    private inner class ProgressSender(private val task: String) {
        private var lastPercent = -1
        private var lastAt = 0L

        fun send(fraction: Double) {
            val clamped = fraction.coerceIn(0.0, 1.0)
            val percent = (clamped * 100).toInt()
            val now = SystemClock.elapsedRealtime()
            if (percent == lastPercent || (percent < 100 && now - lastAt < PROGRESS_INTERVAL_MS)) return
            lastPercent = percent
            lastAt = now
            main.post {
                channel.invokeMethod("progress", mapOf(ARG_TASK to task, "fraction" to clamped))
            }
        }
    }

    /** Lỗi đọc file gốc (khác lỗi ghi khối vào cache). */
    private class UnreadableException : IOException("Cannot read the source file")

    /** Đổi mọi lỗi khi ĐỌC file gốc thành [UnreadableException]. */
    private class ReadErrors(private val inner: InputStream) : InputStream() {
        override fun read(): Int = guard { inner.read() }

        override fun read(b: ByteArray, off: Int, len: Int): Int = guard { inner.read(b, off, len) }

        override fun close() = inner.close()

        private inline fun <T> guard(block: () -> T): T = try {
            block()
        } catch (e: IOException) {
            throw UnreadableException()
        } catch (e: SecurityException) {
            throw UnreadableException()
        }
    }

    private fun releasePersistedRead(uri: Uri) {
        if (uri.scheme != "content") return
        try {
            context.contentResolver.releasePersistableUriPermission(
                uri,
                Intent.FLAG_GRANT_READ_URI_PERMISSION,
            )
        } catch (e: SecurityException) {
            // Không giữ quyền lâu dài cho file này.
        }
    }

    private fun releaseAllPersistedReads() {
        try {
            for (permission in context.contentResolver.persistedUriPermissions) {
                releasePersistedRead(permission.uri)
            }
        } catch (e: Exception) {
            // Không quan trọng: Android giới hạn số quyền, không lộ dữ liệu.
        }
    }

    companion object {
        const val CHANNEL_NAME = "haha/files"
        private const val ARG_TASK = "task"
        private const val REQUEST_PICK_FILE = 4815
        private const val FOLDER = "Haha"
        private const val IO_BUFFER = 64 * 1024
        private const val PROGRESS_INTERVAL_MS = 100L
    }
}
