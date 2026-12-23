package com.braincrown.brain_crown

import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        askForFastestScreen()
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
