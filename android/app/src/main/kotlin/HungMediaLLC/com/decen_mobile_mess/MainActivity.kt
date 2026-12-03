package HungMediaLLC.com.decen_mobile_mess

import android.content.Intent
import android.os.Bundle
import io.flutter.embedding.android.FlutterFragmentActivity

/**
 * Shows the engine cached by [HahaApplication]. The engine is never destroyed
 * with the activity, so Dart keeps running after the user leaves the app.
 */
class MainActivity : FlutterFragmentActivity() {
    // 26/11/2026: a FragmentActivity so the fingerprint / face unlock of the
    // app lock (package local_auth, Android BiometricPrompt) can show.

    override fun getCachedEngineId(): String = HahaApplication.ENGINE_ID

    override fun shouldDestroyEngineWithHost(): Boolean = false

    override fun onCreate(savedInstanceState: Bundle?) {
        // Before anything is drawn: the screenshot block must hold from the
        // first frame.
        SecureScreen.apply(this)
        super.onCreate(savedInstanceState)
        platformChannel().attachActivity(this)
        fileChannel().attachActivity(this)
        qrChannel().attachActivity(this)
        // Module 9: "Recents" shows the chosen name and icon, not "Haha".
        AppIcons.applyTaskDescription(this)
        // A recreated activity carries the old intent: only fresh starts count.
        if (savedInstanceState == null) {
            handleNotificationTap(intent)
            handleHahaLink(intent)
        }
    }

    override fun onResume() {
        super.onResume()
        // In the foreground the background service may always start: restart
        // it if Android refused an earlier start from background.
        KeepAliveService.resumeIfEnabled(this)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        handleNotificationTap(intent)
        handleHahaLink(intent)
    }

    override fun onDestroy() {
        platformChannel().detachActivity(this)
        fileChannel().detachActivity(this)
        qrChannel().detachActivity(this)
        super.onDestroy()
    }

    /**
     * The system pickers answer here (module 2: "pickFile", module 3:
     * "pickImage").
     */
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (fileChannel().onActivityResult(requestCode, resultCode, data)) return
        if (qrChannel().onActivityResult(requestCode, resultCode, data)) return
        super.onActivityResult(requestCode, resultCode, data)
    }

    /** Reads the peer of a tapped message notification (see [MessageNotifications]). */
    private fun handleNotificationTap(intent: Intent?) {
        if (intent == null) return
        // Reopened from Recents: the old tap was already handled.
        if ((intent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY) != 0) return
        // Null when another app sent the extra (this activity is exported).
        val peer = MessageNotifications.takeTappedPeer(this, intent) ?: return
        platformChannel().onNotificationTap(peer)
    }

    /**
     * Module 3: a haha:// link opened the app (a Haha QR code scanned with the
     * phone's camera or another app). Dart checks the link again
     * (`ContactLink.parse`): this activity is exported, so any app can send one.
     */
    private fun handleHahaLink(intent: Intent?) {
        if (intent == null || intent.action != Intent.ACTION_VIEW) return
        // Reopened from Recents: the old link was already handled.
        if ((intent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY) != 0) return
        val data = intent.data ?: return
        if (!HahaQrChannel.LINK_SCHEME.equals(data.scheme, ignoreCase = true)) return
        val link = data.toString()
        if (link.length > HahaQrChannel.MAX_LINK_LENGTH) return
        qrChannel().onLink(link)
    }

    private fun platformChannel(): HahaPlatformChannel =
        (application as HahaApplication).platformChannel

    private fun fileChannel(): HahaFileChannel =
        (application as HahaApplication).fileChannel

    private fun qrChannel(): HahaQrChannel =
        (application as HahaApplication).qrChannel
}
