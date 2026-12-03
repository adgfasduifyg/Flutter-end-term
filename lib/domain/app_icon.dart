/// Module 9: tên và biểu tượng của Haha trên màn hình chính của điện thoại.
///
/// Người dùng chọn một trong 5 lựa chọn; 4 lựa chọn ngụy trang làm Haha trông
/// như một ứng dụng bình thường (ghi chú, thời tiết, lịch, ghi âm) cho người
/// nhìn lướt qua màn hình. Bên trong app vẫn là Haha. Android vẫn ghi "Haha"
/// trong thông báo và trong Cài đặt > Ứng dụng.
library;

import '../l10n/l10n.dart';

enum AppIcon {
  haha('Haha', 'LaunchHaha'),
  notepad('Notepad', 'LaunchNotepad'),
  weather('Weather', 'LaunchWeather'),
  calendar('Calendar', 'LaunchCalendar'),
  recorder('Recorder', 'LaunchRecorder');

  const AppIcon(this.label, this.entry);

  /// Tên hiện dưới biểu tượng trên màn hình chính.
  final String label;

  /// One line under the name, in the app language.
  String get description => switch (this) {
    AppIcon.haha => l10n.originalIcon,
    AppIcon.notepad => l10n.looksLikeANotesApp,
    AppIcon.weather => l10n.looksLikeAWeatherApp,
    AppIcon.calendar => l10n.looksLikeACalendarApp,
    AppIcon.recorder => l10n.looksLikeAVoiceRecorderApp,
  };

  /// Tên activity Android của lựa chọn (`AppIcons.kt`).
  final String entry;

  /// Null khi [entry] không phải lựa chọn nào.
  static AppIcon? byEntry(String? entry) {
    for (final icon in values) {
      if (icon.entry == entry) return icon;
    }
    return null;
  }
}
