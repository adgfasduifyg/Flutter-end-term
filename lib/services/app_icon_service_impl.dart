import 'package:flutter/foundation.dart';

import '../domain/app_icon.dart';
import '../domain/services.dart';
import '../platform/android_bridge.dart';
import '../l10n/l10n.dart';

/// Module 9: đổi tên và biểu tượng trên màn hình chính qua Android
/// (`AppIcons.kt`, kênh "haha/platform").
class AppIconServiceImpl implements AppIconService {
  AppIconServiceImpl(this._bridge);

  final AndroidBridge _bridge;
  final ValueNotifier<AppIcon> _current = ValueNotifier<AppIcon>(AppIcon.haha);

  @override
  ValueListenable<AppIcon> get current => _current;

  @override
  Future<void> load() async {
    final icon = AppIcon.byEntry(await _bridge.getAppIcon());
    if (icon != null) _current.value = icon;
  }

  @override
  Future<void> setIcon(AppIcon icon) async {
    if (icon == _current.value) return;
    if (!await _bridge.setAppIcon(icon.entry)) {
      throw StateError(l10n.couldNotChangeTheIconTry);
    }
    _current.value = icon;
  }
}
