package HungMediaLLC.com.decen_mobile_mess

import android.app.Notification
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.os.Build
import android.os.IBinder

/**
 * Foreground service of type remoteMessaging. It does no work itself: it only
 * keeps the process (and the cached Flutter engine with its relay connection)
 * alive when the app is in background, behind a quiet persistent notification.
 *
 * Whether it should run is remembered in SharedPreferences, so [BootReceiver]
 * can start it again after a reboot or an app update.
 */
class KeepAliveService : Service() {

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onCreate() {
        super.onCreate()
        isRunning = true
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        startPending = false
        try {
            val notification = buildNotification()
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
                startForeground(
                    NOTIFICATION_ID,
                    notification,
                    ServiceInfo.FOREGROUND_SERVICE_TYPE_REMOTE_MESSAGING,
                )
            } else {
                startForeground(NOTIFICATION_ID, notification)
            }
        } catch (e: RuntimeException) {
            // Android refused the foreground start (for example a sticky
            // restart from background without the battery exemption).
            stopSelf()
            return START_NOT_STICKY
        }
        // Turned off while the start was on its way (see stop()).
        if (!isEnabled(this)) {
            stopSelf()
            return START_NOT_STICKY
        }
        return START_STICKY
    }

    override fun onDestroy() {
        isRunning = false
        super.onDestroy()
    }

    private fun buildNotification(): Notification {
        // Same intent as the launcher icon: brings the existing task to front.
        val open = Intent(this, MainActivity::class.java)
            .setAction(Intent.ACTION_MAIN)
            .addCategory(Intent.CATEGORY_LAUNCHER)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        val contentIntent = PendingIntent.getActivity(
            this,
            0,
            open,
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
        return Notification.Builder(this, MessageNotifications.CHANNEL_KEEP_ALIVE)
            .setSmallIcon(R.drawable.ic_stat_haha)
            .setColor(MessageNotifications.accentColor(this))
            .setContentTitle(MessageNotifications.text(this, "keepAlive", R.string.keep_alive_text))
            .setContentIntent(contentIntent)
            .setOngoing(true)
            .setShowWhen(false)
            .setCategory(Notification.CATEGORY_SERVICE)
            .build()
    }

    companion object {
        private const val NOTIFICATION_ID = 1
        private const val PREFS_NAME = "haha_background"
        private const val KEY_ENABLED = "keep_alive_enabled"

        /** True between onCreate and onDestroy. Only touched on the main thread. */
        var isRunning = false
            private set

        /** startForegroundService was called and onStartCommand did not run yet. */
        private var startPending = false

        /** The remembered choice: should the service run (also after reboot)? */
        fun isEnabled(context: Context): Boolean =
            prefs(context).getBoolean(KEY_ENABLED, false)

        /** Remembers "on" and starts the service. Returns false if Android refused. */
        fun start(context: Context): Boolean {
            setEnabled(context, true)
            return launch(context)
        }

        /**
         * Starts the service again when it should run but does not. Called
         * when Haha comes to the foreground, where Android always allows it:
         * a start from background (Dart main after a sticky restart, or the
         * user leaving during startup) is refused on Android 12+, and nothing
         * else would retry while the process lives.
         */
        fun resumeIfEnabled(context: Context) {
            if (isRunning || startPending || !isEnabled(context)) return
            launch(context)
        }

        /** Starts the service without changing the remembered choice. */
        fun launch(context: Context): Boolean {
            return try {
                context.startForegroundService(Intent(context, KeepAliveService::class.java))
                startPending = true
                true
            } catch (e: RuntimeException) {
                // ForegroundServiceStartNotAllowedException (Android 12+) or
                // SecurityException.
                false
            }
        }

        /** Remembers "off" and stops the service. */
        fun stop(context: Context) {
            setEnabled(context, false)
            // Stopping before startForeground() was called makes Android crash
            // the app, so a pending start stops itself in onStartCommand.
            if (!startPending) {
                context.stopService(Intent(context, KeepAliveService::class.java))
            }
        }

        private fun setEnabled(context: Context, value: Boolean) {
            prefs(context).edit().putBoolean(KEY_ENABLED, value).apply()
            BootReceiver.setEnabled(context, value)
        }

        private fun prefs(context: Context) =
            context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
    }
}
