package HungMediaLLC.com.decen_mobile_mess

import android.app.RemoteInput
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/**
 * 26/11/2026: the "Trả lời" and "Đã đọc" buttons of a message notification.
 * Not exported: only our own PendingIntents reach it, and they also carry
 * the install's tap token (see [MessageNotifications]). The action goes to
 * Dart through the "haha/platform" channel; the cached engine already runs
 * (it lives in [HahaApplication]).
 */
class NotificationActionReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val action = when (intent.action) {
            MessageNotifications.ACTION_REPLY -> "reply"
            MessageNotifications.ACTION_MARK_READ -> "markRead"
            else -> return
        }
        val peer = MessageNotifications.takeTappedPeer(context, intent) ?: return
        val text = RemoteInput.getResultsFromIntent(intent)
            ?.getCharSequence(MessageNotifications.KEY_REPLY_TEXT)
            ?.toString()
            ?.trim()
        if (action == "reply" && text.isNullOrEmpty()) return
        val app = context.applicationContext as? HahaApplication ?: return
        app.platformChannel.onNotificationAction(action, peer, text)
    }
}
