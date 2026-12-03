package HungMediaLLC.com.decen_mobile_mess

import java.io.IOException
import java.io.InputStream
import java.io.OutputStream
import java.nio.ByteBuffer
import java.security.GeneralSecurityException
import java.security.MessageDigest
import javax.crypto.Cipher
import javax.crypto.spec.GCMParameterSpec
import javax.crypto.spec.SecretKeySpec

/**
 * Mã hoá / giải mã "khối file Haha" (module 2: chia sẻ file qua easysend.co).
 *
 * Định dạng được mô tả đầy đủ ở `lib/files/haha_file_format.dart`; lớp này
 * phải cho ra ĐÚNG TỪNG BYTE như bản Dart `lib/files/dart_file_cipher.dart`
 * (đã kiểm tra chéo bằng bộ vector `test/fixtures/haha_file_vectors.json`).
 *
 * Tóm tắt:
 *   đầu khối 49 byte = "HAHAF" | phiên bản 1 | cỡ đoạn (u32 big-endian)
 *                      | muối (32) | tiền tố nonce (7)
 *   sau đó là các đoạn AES-256-GCM: bản mã của tối đa "cỡ đoạn" byte + tag 16 byte,
 *   nonce = tiền tố (7) | số thứ tự đoạn (u32 big-endian) | cờ đoạn cuối (1),
 *   AAD = 49 byte đầu khối.
 *
 * Vì sao làm bằng Kotlin: AES-GCM của Android dùng lệnh AES phần cứng của
 * CPU nên nhanh hơn hàng trăm lần so với Dart thuần; file tới 500 MB vẫn mã
 * hoá được trong vài giây đến vài chục giây trên máy yếu.
 *
 * Lớp này chỉ dùng Java chuẩn (InputStream/OutputStream, javax.crypto), không
 * dùng API riêng của Android, để chạy và kiểm thử được cả trên máy tính.
 * Khoá file (32 byte) do phía Dart tính rồi truyền sang (HKDF từ khoá hội
 * thoại NIP-44); Kotlin không bao giờ thấy khoá riêng tư Nostr.
 */
object HahaFileCipher {
    const val VERSION = 1
    const val MAGIC_LENGTH = 5
    const val SALT_LENGTH = 32
    const val NONCE_PREFIX_LENGTH = 7
    const val NONCE_LENGTH = 12
    const val TAG_LENGTH = 16
    const val KEY_LENGTH = 32
    const val HEADER_LENGTH = MAGIC_LENGTH + 1 + 4 + SALT_LENGTH + NONCE_PREFIX_LENGTH // 49
    const val DEFAULT_CHUNK_SIZE = 1 shl 20 // 1 MiB
    const val MIN_CHUNK_SIZE = 16
    const val MAX_CHUNK_SIZE = 8 shl 20

    private val MAGIC = byteArrayOf(0x48, 0x41, 0x48, 0x41, 0x46) // "HAHAF"

    /** Kết quả mã hoá: mã băm SHA-256 (hex) và kích thước của khối, kích thước file gốc. */
    class EncryptResult(val sha256Hex: String, val blobSize: Long, val plainSize: Long)

    /** Khối không phải file Haha, bị hỏng, bị sửa, bị cắt cụt hoặc khoá sai. */
    class BadBlobException(message: String) : IOException(message)

    /** File gốc vượt quá giới hạn kích thước trong lúc đọc. */
    class TooLargeException : IOException("File quá lớn")

    /** Người dùng huỷ (hoặc app xoá dữ liệu) giữa chừng. */
    class CancelledException : IOException("Đã huỷ")

    /** Đầu khối đã đọc. [bytes] là 49 byte gốc, cũng là AAD của mọi đoạn. */
    class Header(val bytes: ByteArray, val chunkSize: Int, val salt: ByteArray, val noncePrefix: ByteArray)

    /** Tạo 49 byte đầu khối (giống `HahaFileFormat.buildHeader` bên Dart). */
    fun buildHeader(salt: ByteArray, noncePrefix: ByteArray, chunkSize: Int = DEFAULT_CHUNK_SIZE): ByteArray {
        require(salt.size == SALT_LENGTH) { "salt must be $SALT_LENGTH bytes" }
        require(noncePrefix.size == NONCE_PREFIX_LENGTH) { "nonce prefix must be $NONCE_PREFIX_LENGTH bytes" }
        require(chunkSize in MIN_CHUNK_SIZE..MAX_CHUNK_SIZE) { "bad chunk size" }
        return ByteBuffer.allocate(HEADER_LENGTH)
            .put(MAGIC)
            .put(VERSION.toByte())
            .putInt(chunkSize) // ByteBuffer mặc định big-endian
            .put(salt)
            .put(noncePrefix)
            .array()
    }

    /** Đọc và kiểm tra đầu khối. Ném [BadBlobException] nếu không hợp lệ. */
    fun parseHeader(bytes: ByteArray): Header {
        if (bytes.size < HEADER_LENGTH) throw BadBlobException("Khối mã hoá quá ngắn")
        for (i in 0 until MAGIC_LENGTH) {
            if (bytes[i] != MAGIC[i]) throw BadBlobException("Không phải file Haha")
        }
        if (bytes[MAGIC_LENGTH].toInt() != VERSION) throw BadBlobException("Phiên bản file không hỗ trợ")
        val raw = bytes.copyOf(HEADER_LENGTH)
        val buffer = ByteBuffer.wrap(raw)
        // Đọc u32 vào Long để số lớn (bit cao = 1) không thành số âm.
        val chunkSize = buffer.getInt(MAGIC_LENGTH + 1).toLong() and 0xFFFFFFFFL
        if (chunkSize < MIN_CHUNK_SIZE || chunkSize > MAX_CHUNK_SIZE) {
            throw BadBlobException("Cỡ đoạn không hợp lệ")
        }
        return Header(
            raw,
            chunkSize.toInt(),
            raw.copyOfRange(10, 10 + SALT_LENGTH),
            raw.copyOfRange(10 + SALT_LENGTH, HEADER_LENGTH),
        )
    }

    /** Đọc đúng 49 byte đầu khối từ [input] rồi kiểm tra. */
    fun readHeader(input: InputStream): Header {
        val bytes = ByteArray(HEADER_LENGTH)
        if (readFully(input, bytes, HEADER_LENGTH) != HEADER_LENGTH) {
            throw BadBlobException("Khối mã hoá quá ngắn")
        }
        return parseHeader(bytes)
    }

    /** Nonce 12 byte của đoạn [index]. */
    fun chunkNonce(noncePrefix: ByteArray, index: Long, last: Boolean): ByteArray {
        require(index in 0..0xFFFFFFFFL) { "chunk index out of range" }
        return ByteBuffer.allocate(NONCE_LENGTH)
            .put(noncePrefix)
            .putInt(index.toInt()) // 4 byte thấp của index, big-endian
            .put(if (last) 1.toByte() else 0.toByte())
            .array()
    }

    /**
     * Mã hoá toàn bộ [input] vào [output] theo định dạng khối Haha.
     *
     * Không cần biết trước kích thước file: mỗi lần đọc trước một đoạn ("đọc
     * vượt") để biết đoạn hiện tại có phải đoạn cuối không. Nhờ vậy vẫn đúng
     * khi Android không báo được kích thước, hoặc báo sai.
     *
     * @param maxPlainSize dừng và ném [TooLargeException] khi file dài hơn.
     * @param onProgress gọi sau mỗi đoạn với số byte gốc đã mã hoá.
     * @param isCancelled kiểm tra giữa các đoạn; true thì ném [CancelledException].
     */
    fun encrypt(
        input: InputStream,
        output: OutputStream,
        key: ByteArray,
        salt: ByteArray,
        noncePrefix: ByteArray,
        chunkSize: Int = DEFAULT_CHUNK_SIZE,
        maxPlainSize: Long = Long.MAX_VALUE,
        onProgress: (Long) -> Unit = {},
        isCancelled: () -> Boolean = { false },
    ): EncryptResult {
        require(key.size == KEY_LENGTH) { "file key must be $KEY_LENGTH bytes" }
        val header = buildHeader(salt, noncePrefix, chunkSize)
        val secretKey = SecretKeySpec(key, "AES")
        val cipher = Cipher.getInstance("AES/GCM/NoPadding")
        // SHA-256 tính dần trên mọi byte ghi ra, để không phải đọc lại khối.
        val digest = MessageDigest.getInstance("SHA-256")
        output.write(header)
        digest.update(header)
        var blobSize = HEADER_LENGTH.toLong()

        var current = ByteArray(chunkSize)
        var next = ByteArray(chunkSize)
        val sealed = ByteArray(chunkSize + TAG_LENGTH)
        var currentLength = readFully(input, current, chunkSize)
        var plainSize = currentLength.toLong()
        var index = 0L
        while (true) {
            if (isCancelled()) throw CancelledException()
            if (plainSize > maxPlainSize) throw TooLargeException()
            // Đọc vượt: đoạn hiện tại là đoạn cuối khi không còn byte nào sau nó.
            // Đoạn hiện tại chưa đầy cũng có nghĩa là đã hết file.
            val nextLength = if (currentLength < chunkSize) 0 else readFully(input, next, chunkSize)
            val last = nextLength == 0
            cipher.init(
                Cipher.ENCRYPT_MODE,
                secretKey,
                GCMParameterSpec(TAG_LENGTH * 8, chunkNonce(noncePrefix, index, last)),
            )
            cipher.updateAAD(header)
            val sealedLength = cipher.doFinal(current, 0, currentLength, sealed, 0)
            output.write(sealed, 0, sealedLength)
            digest.update(sealed, 0, sealedLength)
            blobSize += sealedLength
            onProgress(plainSize)
            if (last) break
            // Đổi vai hai bộ đệm thay vì cấp phát mới cho mỗi đoạn.
            val swap = current
            current = next
            next = swap
            currentLength = nextLength
            plainSize += nextLength
            index++
        }
        output.flush()
        return EncryptResult(toHex(digest.digest()), blobSize, plainSize)
    }

    /**
     * Giải mã khối [input] (đã bỏ qua đầu khối, tức là [header] đã được đọc
     * bằng [readHeader]) vào [output].
     *
     * Mỗi đoạn chỉ được ghi ra SAU KHI tag của nó đã được kiểm tra đúng. Nếu
     * một đoạn sau đó hỏng, phần đã ghi phải bị nơi gọi xoá đi (xem
     * HahaFileChannel: file trong Download chỉ hiện ra khi giải mã xong).
     *
     * @param onProgress gọi sau mỗi đoạn với số byte KHỐI đã đọc (kể cả đầu khối).
     * @throws BadBlobException khi khoá sai, dữ liệu bị sửa, bị cắt cụt, đảo thứ tự đoạn.
     */
    fun decrypt(
        header: Header,
        input: InputStream,
        output: OutputStream,
        key: ByteArray,
        onProgress: (Long) -> Unit = {},
        isCancelled: () -> Boolean = { false },
    ) {
        require(key.size == KEY_LENGTH) { "file key must be $KEY_LENGTH bytes" }
        val secretKey = SecretKeySpec(key, "AES")
        val cipher = Cipher.getInstance("AES/GCM/NoPadding")
        val full = header.chunkSize + TAG_LENGTH
        var current = ByteArray(full)
        var next = ByteArray(full)
        val plain = ByteArray(full)
        var currentLength = readFully(input, current, full)
        // Ít nhất phải có một đoạn, và đoạn nào cũng phải có đủ tag.
        if (currentLength < TAG_LENGTH) throw BadBlobException("Khối mã hoá bị cắt cụt")
        var read = HEADER_LENGTH.toLong() + currentLength
        var index = 0L
        while (true) {
            if (isCancelled()) throw CancelledException()
            val nextLength = if (currentLength < full) 0 else readFully(input, next, full)
            val last = nextLength == 0
            if (!last && nextLength < TAG_LENGTH) throw BadBlobException("Khối mã hoá bị cắt cụt")
            val plainLength = try {
                cipher.init(
                    Cipher.DECRYPT_MODE,
                    secretKey,
                    GCMParameterSpec(TAG_LENGTH * 8, chunkNonce(header.noncePrefix, index, last)),
                )
                cipher.updateAAD(header.bytes)
                cipher.doFinal(current, 0, currentLength, plain, 0)
            } catch (e: GeneralSecurityException) {
                // AEADBadTagException và các lỗi tương tự: không nói rõ lý do.
                throw BadBlobException("Khối mã hoá bị hỏng hoặc sai khoá")
            }
            output.write(plain, 0, plainLength)
            onProgress(read)
            if (last) break
            val swap = current
            current = next
            next = swap
            currentLength = nextLength
            read += nextLength
            index++
        }
        output.flush()
    }

    /** Đọc tới khi đầy [length] byte hoặc hết dữ liệu; trả về số byte đã đọc. */
    private fun readFully(input: InputStream, buffer: ByteArray, length: Int): Int {
        var total = 0
        while (total < length) {
            val n = input.read(buffer, total, length - total)
            if (n < 0) break
            total += n
        }
        return total
    }

    private fun toHex(bytes: ByteArray): String {
        val digits = "0123456789abcdef"
        val out = StringBuilder(bytes.size * 2)
        for (b in bytes) {
            val v = b.toInt() and 0xFF
            out.append(digits[v ushr 4]).append(digits[v and 0x0F])
        }
        return out.toString()
    }
}
