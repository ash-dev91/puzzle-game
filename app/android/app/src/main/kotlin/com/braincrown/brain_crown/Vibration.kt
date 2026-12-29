package com.braincrown.brain_crown

import android.content.Context
import android.media.AudioAttributes
import android.os.Build
import android.os.VibrationAttributes
import android.os.VibrationEffect
import android.os.Vibrator

/**
 * Vibrates as a game and not as a key. Phones have a setting that turns off
 * the vibration of every key and button, and some come with it off. The player
 * chooses in the game's own settings instead.
 *
 * Android 11 and 12 don't know the difference, so there the phone's setting
 * still counts.
 */
class Vibration(context: Context) {
    private val motor = context.getSystemService(Vibrator::class.java)

    /** [name] is one of the patterns in vibration.dart. */
    fun start(name: String): Boolean {
        val effect = when (name) {
            "tap" -> short(VibrationEffect.EFFECT_CLICK, 0, 30)
            "thud" -> short(VibrationEffect.EFFECT_HEAVY_CLICK, 0, 60)
            "right" -> short(VibrationEffect.EFFECT_DOUBLE_CLICK, 0, 40, 80, 40)
            "wrong" -> pattern(0, 200)
            else -> return false
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            motor.vibrate(effect, VibrationAttributes.createForUsage(VibrationAttributes.USAGE_MEDIA))
        } else {
            val game = AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_GAME).build()
            @Suppress("DEPRECATION")
            motor.vibrate(effect, game)
        }
        return true
    }

    /**
     * The phone's own [effect], or else a pattern. Android has a replacement
     * too, but it is too short to feel on a phone with a simple motor.
     */
    private fun short(effect: Int, vararg times: Long): VibrationEffect =
        if (motor.areAllEffectsSupported(effect) == Vibrator.VIBRATION_EFFECT_SUPPORT_YES) {
            VibrationEffect.createPredefined(effect)
        } else {
            pattern(*times)
        }

    /** Milliseconds of rest and of vibration, in turns. */
    private fun pattern(vararg times: Long): VibrationEffect =
        VibrationEffect.createWaveform(times, -1)
}
