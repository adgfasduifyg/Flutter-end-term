package HungMediaLLC.com.decen_mobile_mess

import android.content.BroadcastReceiver
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager

/**
 * Starts [KeepAliveService] again after a reboot or an app update, but only
 * when background mode was on. Starting the process already runs Dart (the
 * engine is created in [HahaApplication]), so messaging reconnects by itself.
 *
 * For the same reason the receiver is disabled while background mode is off:
 * otherwise every boot would start Haha, and Dart would connect to the relays
 * although the user chose not to run in background.
 */
class BootReceiver : BroadcastReceiver() {

    override fun onReceive(context: Context, intent: Intent) {
        when (intent.action) {
            Intent.ACTION_BOOT_COMPLETED, Intent.ACTION_MY_PACKAGE_REPLACED -> {
                if (KeepAliveService.isEnabled(context)) KeepAliveService.launch(context)
            }
        }
    }

    companion object {
        /** Lets Android start Haha for these broadcasts, or not. */
        fun setEnabled(context: Context, enabled: Boolean) {
            val state = if (enabled) {
                PackageManager.COMPONENT_ENABLED_STATE_ENABLED
            } else {
                PackageManager.COMPONENT_ENABLED_STATE_DISABLED
            }
            try {
                context.packageManager.setComponentEnabledSetting(
                    ComponentName(context, BootReceiver::class.java),
                    state,
                    // Without this flag Android kills the app right away.
                    PackageManager.DONT_KILL_APP,
                )
            } catch (e: RuntimeException) {
                // Best effort: onReceive still checks the remembered choice.
            }
        }
    }
}
