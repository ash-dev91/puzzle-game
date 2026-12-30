package com.braincrown.brain_crown

import android.os.Bundle
import androidx.activity.enableEdgeToEdge
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// Only this kind of activity has enableEdgeToEdge. From Android 15 on, every
// game goes up to the edges of the screen by itself.
class MainActivity : FlutterFragmentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        enableEdgeToEdge()
        askForFastestScreen()
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val vibration = Vibration(this)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "brain_crown/vibration")
            .setMethodCallHandler { call, result ->
                if (vibration.start(call.method)) {
                    result.success(null)
                } else {
                    result.notImplemented()
                }
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "brain_crown/copy")
            .setMethodCallHandler { call, result ->
                if (call.method == "code") {
                    result.success(copyCode(this))
                } else {
                    result.notImplemented()
                }
            }
    }

    // The player may have changed the screen's speed in the phone's settings.
    override fun onResume() {
        super.onResume()
        askForFastestScreen()
    }

    /**
     * Asks for the most pictures a second that this screen can show. Some
     * phones with a 120 Hz screen show an app at 60 unless it asks.
     */
    private fun askForFastestScreen() {
        val screen = display ?: return
        val now = screen.mode
        val fastest = screen.supportedModes
            .filter {
                it.physicalWidth == now.physicalWidth &&
                    it.physicalHeight == now.physicalHeight
            }
            .maxByOrNull { it.refreshRate } ?: return
        if (window.attributes.preferredDisplayModeId == fastest.modeId) return
        window.attributes = window.attributes.apply {
            preferredDisplayModeId = fastest.modeId
        }
    }
}
