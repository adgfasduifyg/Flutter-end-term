package HungMediaLLC.com.decen_mobile_mess

import android.content.ContentProvider
import android.content.ContentValues
import android.content.Context
import android.database.Cursor
import android.database.MatrixCursor
import android.net.Uri
import android.os.ParcelFileDescriptor
import android.provider.OpenableColumns
import java.io.File
import java.io.FileNotFoundException

/**
 * Module 3: cho app được chọn trong bảng chia sẻ đọc ảnh mã QR vừa chia sẻ
 * (cache/qr_share/<tên>.png), và không gì khác.
 *
 * - Không xuất ra ngoài (exported = false): app khác chỉ đọc được khi Haha
 *   cấp quyền đọc tạm thời cho đúng link content:// của lần chia sẻ đó
 *   (FLAG_GRANT_READ_URI_PERMISSION, xem [HahaQrChannel]).
 * - Chỉ đọc, chỉ một tầng tên file khớp [NAME_PATTERN]: không thể dùng
 *   "../" để đọc file khác của app.
 *
 * Viết riêng thay cho FileProvider của androidx để không thêm thư viện.
 */
class HahaQrShareProvider : ContentProvider() {

    override fun onCreate(): Boolean = true

    override fun getType(uri: Uri): String? = if (fileFor(uri) != null) "image/png" else null

    override fun openFile(uri: Uri, mode: String): ParcelFileDescriptor {
        if (mode != "r") throw SecurityException("Read only")
        val file = fileFor(uri) ?: throw FileNotFoundException(uri.toString())
        return ParcelFileDescriptor.open(file, ParcelFileDescriptor.MODE_READ_ONLY)
    }

    /** Tên và kích thước ảnh (Gmail, Zalo... hỏi trước khi đọc). */
    override fun query(
        uri: Uri,
        projection: Array<out String>?,
        selection: String?,
        selectionArgs: Array<out String>?,
        sortOrder: String?,
    ): Cursor? {
        val file = fileFor(uri) ?: return null
        val wanted = projection ?: arrayOf(OpenableColumns.DISPLAY_NAME, OpenableColumns.SIZE)
        val columns = wanted.filter { it == OpenableColumns.DISPLAY_NAME || it == OpenableColumns.SIZE }
        val cursor = MatrixCursor(columns.toTypedArray(), 1)
        cursor.addRow(columns.map { if (it == OpenableColumns.DISPLAY_NAME) file.name else file.length() })
        return cursor
    }

    override fun insert(uri: Uri, values: ContentValues?): Uri? =
        throw UnsupportedOperationException("Read only")

    override fun update(uri: Uri, values: ContentValues?, selection: String?, selectionArgs: Array<out String>?): Int = 0

    override fun delete(uri: Uri, selection: String?, selectionArgs: Array<out String>?): Int = 0

    /** File ảnh của [uri], hoặc null khi link không hợp lệ hay file không còn. */
    private fun fileFor(uri: Uri): File? {
        val context = context ?: return null
        if (uri.authority != authority(context)) return null
        val segments = uri.pathSegments
        if (segments.size != 1) return null
        val name = segments[0]
        if (!NAME_PATTERN.matches(name)) return null
        val file = File(File(context.cacheDir, SHARE_DIR), name)
        return if (file.isFile) file else null
    }

    companion object {
        /** Thư mục trong cache chứa ảnh đang chia sẻ. */
        const val SHARE_DIR = "qr_share"

        /** Tên file được phép: chữ cái, số, ".", "-", "_", đuôi ".png". */
        val NAME_PATTERN = Regex("^[A-Za-z0-9_-][A-Za-z0-9._-]{0,80}\\.png$")

        /** Phải khớp `android:authorities` trong AndroidManifest.xml. */
        fun authority(context: Context): String = "${context.packageName}.qrshare"

        fun uriFor(context: Context, fileName: String): Uri =
            Uri.Builder()
                .scheme("content")
                .authority(authority(context))
                .appendPath(fileName)
                .build()
    }
}
