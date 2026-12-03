package HungMediaLLC.com.decen_mobile_mess

import android.Manifest
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.RemoteInput
import android.graphics.drawable.Icon
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import java.security.MessageDigest
import java.security.SecureRandom
import javax.crypto.Mac
import javax.crypto.spec.SecretKeySpec

/**
 * Notification channels and the message notifications (one per chat).
 *
 * Each chat has its own notification tag (with the same id), so a new
 * message replaces the previous notification of that chat. The tag is an
 * HMAC of the peer public key, never the key itself: apps allowed to read
 * notifications (and bug reports) see tags even when the text is hidden.
 * Title and text come from Dart, which already hides the content when the
 * user chose to ("Haha" / "Bạn có tin nhắn mới").
 */
object MessageNotifications {
    const val CHANNEL_MESSAGES = "messages"
    const val CHANNEL_KEEP_ALIVE = "keep_alive"

    /** Intent extra with the peer public key of a tapped notification. */
    private const val EXTRA_PEER = "peer"

    /**
     * Intent extra with a secret only Haha knows. MainActivity is exported
     * (launcher), so any app could send it a "peer" extra; only intents with
     * this token come from our own notifications.
     */
    private const val EXTRA_TAP_TOKEN = "haha_tap_token"
    private const val PREFS_NAME = "haha_notifications"
    private const val KEY_TAP_TOKEN = "tap_token"
    private val PEER_PATTERN = Regex("^[0-9a-f]{64}$")

    /** Haha accent #2AABEE, used to tint the small icon until Dart sends the theme colour. */
    const val ACCENT_COLOR = 0xFF2AABEE.toInt()

    private const val MESSAGE_ID = 1001

    /** 26/11/2026: notification buttons ([NotificationActionReceiver]). */
    const val ACTION_REPLY = "HungMediaLLC.com.decen_mobile_mess.action.REPLY"
    const val ACTION_MARK_READ = "HungMediaLLC.com.decen_mobile_mess.action.MARK_READ"
    const val KEY_REPLY_TEXT = "haha_reply_text"

    /**
     * Texts in the language chosen in the app (Dart sends them with
     * setNativeTexts); the resources are the fallback before Dart ran once.
     */
    private const val TEXTS_PREFS = "haha_native_texts"

    fun text(context: Context, key: String, fallback: Int): String =
        context.getSharedPreferences(TEXTS_PREFS, Context.MODE_PRIVATE).getString(key, null)
            ?: context.getString(fallback)

    /**
     * 28/11/2026, module 10: the colour theme's main colour (6 hex digits,
     * sent with the texts as "accentColor"); Haha blue before that.
     */
    fun accentColor(context: Context): Int {
        val hex = context.getSharedPreferences(TEXTS_PREFS, Context.MODE_PRIVATE)
            .getString("accentColor", null) ?: return ACCENT_COLOR
        return if (Regex("^[0-9a-fA-F]{6}$").matches(hex)) (0xFF000000 or hex.toLong(16)).toInt() else ACCENT_COLOR
    }

    /** Saves [texts] (key -> text) and renames the channels. */
    fun setTexts(context: Context, texts: Map<String, String>) {
        val edit = context.getSharedPreferences(TEXTS_PREFS, Context.MODE_PRIVATE).edit()
        for ((key, value) in texts) edit.putString(key, value)
        edit.apply()
        createChannels(context)
    }

    /** Creates (or updates the names of) both channels. Safe to call often. */
    fun createChannels(context: Context) {
        val manager = context.getSystemService(NotificationManager::class.java) ?: return
        val messages = NotificationChannel(
            CHANNEL_MESSAGES,
            text(context, "channelMessages", R.string.channel_messages_name),
            NotificationManager.IMPORTANCE_HIGH,
        )
        messages.description =
            text(context, "channelMessagesDescription", R.string.channel_messages_description)
        messages.lockscreenVisibility = Notification.VISIBILITY_PRIVATE
        messages.setShowBadge(true)
        messages.enableVibration(true)

        val keepAlive = NotificationChannel(
            CHANNEL_KEEP_ALIVE,
            text(context, "channelKeepAlive", R.string.channel_keep_alive_name),
            NotificationManager.IMPORTANCE_MIN,
        )
        keepAlive.description =
            text(context, "channelKeepAliveDescription", R.string.channel_keep_alive_description)
        keepAlive.setShowBadge(false)

        manager.createNotificationChannels(listOf(messages, keepAlive))
    }

    /** App notifications are on (and POST_NOTIFICATIONS granted on Android 13+). */
    fun areEnabled(context: Context): Boolean {
        val manager = context.getSystemService(NotificationManager::class.java) ?: return false
        if (!manager.areNotificationsEnabled()) return false
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU &&
            context.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) !=
            PackageManager.PERMISSION_GRANTED
        ) {
            return false
        }
        return true
    }

    /**
     * Shows or replaces the notification of one chat. Silent no-op when
     * disabled. 26/11/2026: with [readLabel] a "Đã đọc" button, with
     * [replyLabel] a "Trả lời" button that takes a text (none while the app
     * lock is on: a reply from the notification would skip the lock).
     */
    fun show(
        context: Context,
        peer: String,
        title: String,
        body: String,
        replyLabel: String? = null,
        replyHint: String? = null,
        readLabel: String? = null,
    ) {
        val manager = context.getSystemService(NotificationManager::class.java) ?: return
        if (!areEnabled(context)) return

        val tag = chatTag(context, peer)
        val contentIntent = PendingIntent.getActivity(
            context,
            peer.hashCode(),
            openChatIntent(context, peer, tag),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )

        // What the lock screen shows instead of the real title and text.
        val publicVersion = Notification.Builder(context, CHANNEL_MESSAGES)
            .setSmallIcon(R.drawable.ic_stat_haha)
            .setColor(accentColor(context))
            .setContentTitle(text(context, "publicTitle", R.string.notification_public_title))
            .setContentText(text(context, "publicText", R.string.notification_public_text))
            .build()

        val builder = Notification.Builder(context, CHANNEL_MESSAGES)
            .setSmallIcon(R.drawable.ic_stat_haha)
            .setColor(accentColor(context))
            .setContentTitle(title)
            .setContentText(body)
            .setStyle(Notification.BigTextStyle().bigText(body))
            .setContentIntent(contentIntent)
            .setAutoCancel(true)
            .setCategory(Notification.CATEGORY_MESSAGE)
            .setVisibility(Notification.VISIBILITY_PRIVATE)
            .setPublicVersion(publicVersion)
            .setWhen(System.currentTimeMillis())
            .setShowWhen(true)
        if (readLabel != null) {
            val read = PendingIntent.getBroadcast(
                context,
                peer.hashCode() + 1,
                actionIntent(context, ACTION_MARK_READ, peer, tag),
                PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
            )
            builder.addAction(
                Notification.Action.Builder(null as Icon?, readLabel, read)
                    .setSemanticAction(Notification.Action.SEMANTIC_ACTION_MARK_AS_READ)
                    .build(),
            )
        }
        if (replyLabel != null) {
            // RemoteInput fills the intent: it must be mutable (Android 12+).
            val reply = PendingIntent.getBroadcast(
                context,
                peer.hashCode() + 2,
                actionIntent(context, ACTION_REPLY, peer, tag),
                PendingIntent.FLAG_MUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
            )
            val input = RemoteInput.Builder(KEY_REPLY_TEXT).setLabel(replyHint ?: replyLabel).build()
            builder.addAction(
                Notification.Action.Builder(null as Icon?, replyLabel, reply)
                    .addRemoteInput(input)
                    .setSemanticAction(Notification.Action.SEMANTIC_ACTION_REPLY)
                    .build(),
            )
        }
        val notification = builder.build()

        try {
            manager.notify(tag, MESSAGE_ID, notification)
        } catch (e: SecurityException) {
            // Permission revoked in the meantime: skip silently.
        }
    }

    fun cancel(context: Context, peer: String) {
        context.getSystemService(NotificationManager::class.java)
            ?.cancel(chatTag(context, peer), MESSAGE_ID)
    }

    /** Removes every message notification, but not the background one. */
    fun cancelAll(context: Context) {
        val manager = context.getSystemService(NotificationManager::class.java) ?: return
        for (active in manager.activeNotifications) {
            val tag = active.tag
            if (active.id == MESSAGE_ID && tag != null) manager.cancel(tag, MESSAGE_ID)
        }
    }

    /**
     * The peer of a tapped message notification, or null when [intent] did
     * not come from one of our notifications (no token, wrong token, or not a
     * public key). Removes both extras so the tap is handled only once.
     */
    fun takeTappedPeer(context: Context, intent: Intent): String? {
        val peer = intent.getStringExtra(EXTRA_PEER)
        val token = intent.getStringExtra(EXTRA_TAP_TOKEN)
        intent.removeExtra(EXTRA_PEER)
        intent.removeExtra(EXTRA_TAP_TOKEN)
        if (peer == null || token == null || !PEER_PATTERN.matches(peer)) return null
        val expected = tapToken(context)
        val same = MessageDigest.isEqual(token.toByteArray(), expected.toByteArray())
        return if (same) peer else null
    }

    /** Random per install, created with the first notification. */
    private fun tapToken(context: Context): String {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        prefs.getString(KEY_TAP_TOKEN, null)?.let { return it }
        val bytes = ByteArray(16)
        SecureRandom().nextBytes(bytes)
        val token = hex(bytes)
        // commit, not apply: notifications posted now must still match after
        // the process is killed.
        prefs.edit().putString(KEY_TAP_TOKEN, token).commit()
        return token
    }

    /** Notification tag of the chat with [peer]: HMAC-SHA256 keyed by the tap token. */
    private fun chatTag(context: Context, peer: String): String {
        val mac = Mac.getInstance("HmacSHA256")
        mac.init(SecretKeySpec(tapToken(context).toByteArray(), "HmacSHA256"))
        return hex(mac.doFinal(peer.toByteArray()).copyOf(16))
    }

    private fun hex(bytes: ByteArray): String =
        bytes.joinToString("") { ((it.toInt() and 0xff) + 0x100).toString(16).substring(1) }

    /** A button of the chat notification, to [NotificationActionReceiver]. */
    private fun actionIntent(context: Context, action: String, peer: String, tag: String): Intent =
        Intent(context, NotificationActionReceiver::class.java)
            .setAction(action)
            .putExtra(EXTRA_PEER, peer)
            .putExtra(EXTRA_TAP_TOKEN, tapToken(context))
            .setIdentifier(tag + action)

    /** Opens MainActivity with the peer extra (read in MainActivity). */
    private fun openChatIntent(context: Context, peer: String, tag: String): Intent =
        Intent(context, MainActivity::class.java)
            .putExtra(EXTRA_PEER, peer)
            .putExtra(EXTRA_TAP_TOKEN, tapToken(context))
            .addFlags(
                Intent.FLAG_ACTIVITY_NEW_TASK or
                    Intent.FLAG_ACTIVITY_CLEAR_TOP or
                    Intent.FLAG_ACTIVITY_SINGLE_TOP,
            )
            // Extras do not make PendingIntents different; the identifier does
            // (Android 10+), so each chat keeps its own peer.
            .setIdentifier(tag)
}
