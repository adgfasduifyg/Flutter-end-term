package HungMediaLLC.com.decen_mobile_mess

import android.app.Application
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.FlutterEngineCache
import io.flutter.embedding.engine.dart.DartExecutor

/**
 * Creates one Flutter engine for the whole process and caches it.
 *
 * The Dart isolate (and so the relay connection) belongs to the process, not
 * to [MainActivity]: it keeps running when the activity is closed, and
 * [KeepAliveService] keeps the process alive in background.
 */
class HahaApplication : Application() {

    /** The "haha/platform" channel, also used by [MainActivity] for taps. */
    lateinit var platformChannel: HahaPlatformChannel
        private set

    /** The "haha/files" channel (module 2: file sharing), also used by [MainActivity]. */
    lateinit var fileChannel: HahaFileChannel
        private set

    /** The "haha/qr" channel (module 3: QR codes, haha:// links), also used by [MainActivity]. */
    lateinit var qrChannel: HahaQrChannel
        private set

    /** The "haha/tor" channel (module 5: relays through Tor). */
    lateinit var torChannel: HahaTorChannel
        private set

    override fun onCreate() {
        super.onCreate()
        MessageNotifications.createChannels(this)
        // The boot receiver may still be on from an older version or after
        // the app data was cleared: keep it in line with the remembered choice.
        if (!KeepAliveService.isEnabled(this)) BootReceiver.setEnabled(this, false)

        // Plugins are registered by the engine itself (GeneratedPluginRegistrant).
        val engine = FlutterEngine(this)
        platformChannel = HahaPlatformChannel(this, engine.dartExecutor.binaryMessenger)
        fileChannel = HahaFileChannel(this, engine.dartExecutor.binaryMessenger)
        qrChannel = HahaQrChannel(this, engine.dartExecutor.binaryMessenger)
        torChannel = HahaTorChannel(this, engine.dartExecutor.binaryMessenger)
        engine.dartExecutor.executeDartEntrypoint(DartExecutor.DartEntrypoint.createDefault())
        FlutterEngineCache.getInstance().put(ENGINE_ID, engine)
    }

    companion object {
        /** Id of the cached engine, read by [MainActivity.getCachedEngineId]. */
        const val ENGINE_ID = "haha_engine"
    }
}
