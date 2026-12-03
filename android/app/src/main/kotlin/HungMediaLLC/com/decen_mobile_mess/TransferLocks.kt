package HungMediaLLC.com.decen_mobile_mess

import android.content.Context
import android.net.wifi.WifiManager
import android.os.PowerManager

/**
 * Module 7: keeps the CPU and Wi-Fi awake while a file goes directly to or
 * from another phone, so the transfer does not stop when the screen turns
 * off. Called from Dart with "setTransferActive" {active}.
 *
 * Both locks are released as soon as no transfer runs. The wake lock also
 * has a timeout ([MAX_HOLD_MS]) so a bug can never keep the phone awake for
 * ever; Dart turns it on again for a longer transfer.
 */
object TransferLocks {
    /** Longest time the locks stay on without a new "active" call. */
    private const val MAX_HOLD_MS = 30L * 60L * 1000L

    private var wakeLock: PowerManager.WakeLock? = null
    private var wifiLock: WifiManager.WifiLock? = null

    @Synchronized
    fun setActive(context: Context, active: Boolean) {
        if (active) acquire(context.applicationContext) else release()
    }

    private fun acquire(context: Context) {
        try {
            val wake = wakeLock ?: context.getSystemService(PowerManager::class.java)
                ?.newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "Haha:fileTransfer")
                ?.also {
                    it.setReferenceCounted(false)
                    wakeLock = it
                }
            // Starts the timeout again.
            wake?.acquire(MAX_HOLD_MS)
        } catch (e: SecurityException) {
            // Without the lock the transfer still runs while the screen is on.
        }
        try {
            if (wifiLock == null) {
                val wifi = context.getSystemService(WifiManager::class.java) ?: return
                @Suppress("DEPRECATION")
                val lock = wifi.createWifiLock(WifiManager.WIFI_MODE_FULL_HIGH_PERF, "Haha:fileTransfer")
                lock.setReferenceCounted(false)
                lock.acquire()
                wifiLock = lock
            }
        } catch (e: SecurityException) {
            // Same as above.
        } catch (e: UnsupportedOperationException) {
            // Some phones refuse Wi-Fi locks: mobile data still works.
        }
    }

    private fun release() {
        try {
            wakeLock?.takeIf { it.isHeld }?.release()
        } catch (e: RuntimeException) {
            // Already released by its timeout.
        }
        try {
            wifiLock?.takeIf { it.isHeld }?.release()
        } catch (e: RuntimeException) {
            // Already released.
        }
        wifiLock = null
    }
}
