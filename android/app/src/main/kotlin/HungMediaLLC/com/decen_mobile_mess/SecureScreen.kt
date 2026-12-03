package HungMediaLLC.com.decen_mobile_mess

import android.app.Activity
import android.content.Context
import android.view.WindowManager

/**
 * 26/11/2026: the optional "Chặn chụp màn hình" setting. FLAG_SECURE stops
 * screenshots and screen recording of Haha and hides its content in the
 * Recents screen. The choice is kept in SharedPreferences so a new activity
 * applies it before Flutter draws its first frame.
 */
object SecureScreen {
    private const val PREFS = "haha_secure_screen"
    private const val KEY_ON = "on"

    fun set(context: Context, on: Boolean) {
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit().putBoolean(KEY_ON, on).apply()
    }

    fun isOn(context: Context): Boolean =
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).getBoolean(KEY_ON, false)

    fun apply(activity: Activity) {
        activity.runOnUiThread {
            if (isOn(activity)) {
                activity.window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
            } else {
                activity.window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
            }
        }
    }
}
