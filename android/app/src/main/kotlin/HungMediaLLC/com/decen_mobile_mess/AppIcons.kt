package HungMediaLLC.com.decen_mobile_mess

import android.app.Activity
import android.app.ActivityManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.os.Bundle

/**
 * Module 9: tên và biểu tượng của Haha trên màn hình chính: Haha (gốc),
 * Notepad, Weather, Calendar hoặc Recorder.
 *
 * Mỗi lựa chọn là một activity nhỏ ([LauncherEntry]) có nhãn và biểu tượng
 * riêng trong AndroidManifest.xml, chỉ một cái được bật. Chạm vào biểu tượng
 * thì activity đó mở [MainActivity] rồi đóng ngay. Dùng activity thật (không
 * dùng activity-alias) vì công cụ `flutter run` chỉ tìm activity thật có
 * MAIN/LAUNCHER để mở app.
 *
 * Đổi biểu tượng bằng PackageManager (bật cái mới trước, rồi tắt các cái
 * khác, không đóng app). Lựa chọn nằm trong Android, không trong Isar, nên
 * xoá khẩn cấp vẫn giữ biểu tượng ngụy trang (chủ ý: không lộ lại "Haha").
 *
 * Android vẫn ghi "Haha" trong thông báo và trong Cài đặt > Ứng dụng: tên
 * của ứng dụng (application label) không đổi được lúc chạy.
 */
object AppIcons {
    /** Tên lớp của từng lựa chọn, đúng như Dart gửi ("LaunchNotepad"...). */
    val ENTRIES = listOf("LaunchHaha", "LaunchNotepad", "LaunchWeather", "LaunchCalendar", "LaunchRecorder")

    private const val DEFAULT_ENTRY = "LaunchHaha"

    private fun component(context: Context, entry: String) =
        ComponentName(context.packageName, "${context.packageName}.$entry")

    private fun isEnabled(context: Context, entry: String): Boolean {
        val state = context.packageManager.getComponentEnabledSetting(component(context, entry))
        return when (state) {
            PackageManager.COMPONENT_ENABLED_STATE_ENABLED -> true
            PackageManager.COMPONENT_ENABLED_STATE_DEFAULT -> entry == DEFAULT_ENTRY
            else -> false
        }
    }

    /** Lựa chọn đang bật (Haha khi không có cái nào, không bao giờ xảy ra). */
    fun current(context: Context): String =
        ENTRIES.firstOrNull { isEnabled(context, it) } ?: DEFAULT_ENTRY

    /** Bật [entry], tắt các lựa chọn khác. false khi [entry] không có. */
    fun set(context: Context, entry: String): Boolean {
        if (entry !in ENTRIES) return false
        val pm = context.packageManager
        // Bật cái mới trước: lúc nào cũng còn một biểu tượng để mở Haha.
        pm.setComponentEnabledSetting(
            component(context, entry),
            PackageManager.COMPONENT_ENABLED_STATE_ENABLED,
            PackageManager.DONT_KILL_APP,
        )
        for (other in ENTRIES) {
            if (other == entry) continue
            pm.setComponentEnabledSetting(
                component(context, other),
                PackageManager.COMPONENT_ENABLED_STATE_DISABLED,
                PackageManager.DONT_KILL_APP,
            )
        }
        return true
    }

    /** Nhãn và biểu tượng của [entry] (cho màn "Gần đây"). */
    private fun labelAndIcon(entry: String): Pair<String, Int> = when (entry) {
        "LaunchNotepad" -> "Notepad" to R.mipmap.ic_disguise_notepad
        "LaunchWeather" -> "Weather" to R.mipmap.ic_disguise_weather
        "LaunchCalendar" -> "Calendar" to R.mipmap.ic_disguise_calendar
        "LaunchRecorder" -> "Recorder" to R.mipmap.ic_disguise_recorder
        else -> "Haha" to R.mipmap.ic_launcher
    }

    /**
     * Màn "Gần đây" (Recents) hiện tên và biểu tượng của lựa chọn đang bật,
     * không phải "Haha".
     */
    fun applyTaskDescription(activity: Activity) {
        val (label, icon) = labelAndIcon(current(activity))
        val description = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            ActivityManager.TaskDescription.Builder().setLabel(label).setIcon(icon).build()
        } else {
            @Suppress("DEPRECATION")
            ActivityManager.TaskDescription(label, icon)
        }
        activity.setTaskDescription(description)
    }
}

/**
 * Module 9: một biểu tượng trên màn hình chính. Mở [MainActivity] (giữ
 * nguyên các extra của `flutter run`) rồi đóng ngay, không vẽ gì.
 */
abstract class LauncherEntry : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val open = Intent(this, MainActivity::class.java).apply {
            action = Intent.ACTION_MAIN
            addCategory(Intent.CATEGORY_LAUNCHER)
            intent?.extras?.let { putExtras(it) }
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        }
        startActivity(open)
        finish()
        // Không có hiệu ứng chuyển cảnh giữa hai activity.
        @Suppress("DEPRECATION")
        overridePendingTransition(0, 0)
    }
}

class LaunchHaha : LauncherEntry()

class LaunchNotepad : LauncherEntry()

class LaunchWeather : LauncherEntry()

class LaunchCalendar : LauncherEntry()

class LaunchRecorder : LauncherEntry()
