package com.xocami.ringtoy

import android.media.AudioManager
import android.os.Build
import android.os.Bundle
import android.os.VibrationAttributes
import android.os.VibrationEffect
import android.os.Vibrator
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // The volume keys set the volume of the game's sounds, even between two sounds.
        volumeControlStream = AudioManager.STREAM_MUSIC
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.xocami.ringtoy/haptics")
            .setMethodCallHandler { call, result ->
                // Phones older than Android 10 have no predefined effects, so
                // they get a plain buzz of this many milliseconds and strength.
                when (call.method) {
                    "light" -> vibrate(VibrationEffect.EFFECT_CLICK, 20, 160)
                    "medium" -> vibrate(VibrationEffect.EFFECT_HEAVY_CLICK, 40, 255)
                    else -> return@setMethodCallHandler result.notImplemented()
                }
                result.success(null)
            }
    }

    private fun vibrate(effect: Int, fallbackMillis: Long, fallbackAmplitude: Int) {
        val vibrator = getSystemService(Vibrator::class.java) ?: return
        if (!vibrator.hasVibrator()) return
        when {
            // Touch feedback follows the phone's own setting for it.
            Build.VERSION.SDK_INT >= 33 -> vibrator.vibrate(
                VibrationEffect.createPredefined(effect),
                VibrationAttributes.createForUsage(VibrationAttributes.USAGE_TOUCH),
            )
            Build.VERSION.SDK_INT >= 29 -> vibrator.vibrate(VibrationEffect.createPredefined(effect))
            Build.VERSION.SDK_INT >= 26 -> vibrator.vibrate(
                VibrationEffect.createOneShot(fallbackMillis, fallbackAmplitude),
            )
            else -> @Suppress("DEPRECATION") vibrator.vibrate(fallbackMillis)
        }
    }
}
