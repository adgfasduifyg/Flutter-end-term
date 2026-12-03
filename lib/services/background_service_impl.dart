import '../domain/services.dart';
import '../platform/android_bridge.dart';

/// [BackgroundService] backed by the Kotlin `KeepAliveService` (foreground
/// service of type remoteMessaging). Starting it also remembers the choice,
/// so Android restarts it after a reboot; stopping it forgets it.
class BackgroundServiceImpl implements BackgroundService {
  BackgroundServiceImpl({required this._bridge});

  final AndroidBridge _bridge;

  @override
  Future<void> start() => _bridge.startKeepAlive();

  @override
  Future<void> stop() => _bridge.stopKeepAlive();

  @override
  Future<bool> isRunning() => _bridge.isKeepAliveRunning();

  @override
  Future<void> setTransferActive(bool active) => _bridge.setTransferActive(active);
}
