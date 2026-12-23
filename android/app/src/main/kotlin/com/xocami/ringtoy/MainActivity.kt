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
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.xocami.ringtoy/ads")
            .setMethodCallHandler { call, result ->
                if (call.method != "units") return@setMethodCallHandler result.notImplemented()
                // Set per build type in build.gradle.kts.
                result.success(
                    mapOf(
                        "banner" to getString(R.string.admob_banner_unit),
                        "interstitial" to getString(R.string.admob_interstitial_unit),
                    ),
                )
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.xocami.ringtoy/haptics")
            .setMethodCallHandler { call, result ->
                // Phones older than Android 10 have no predefined effects, so
                // they get a plain buzz of this many milliseconds and strength.
                when (call.method) {
                    "light" -> vibrate(VibrationEffect.EFFECT_CLICK, 20, 160)
                    "medium" -> vibrate(VibrationEffect.EFFECT_HEAVY_CLICK, 40, 255)
                    // No predefined effect is stronger than the medium one, so
                    // every phone gets the plain buzz.
                    "strong" -> vibrate(null, 250, 255)
                    else -> return@setMethodCallHandler result.notImplemented()
                }
                result.success(null)
            }
    }

    private fun vibrate(predefined: Int?, millis: Long, amplitude: Int) {
        val vibrator = getSystemService(Vibrator::class.java) ?: return
        if (!vibrator.hasVibrator()) return
        if (Build.VERSION.SDK_INT < 26) {
            @Suppress("DEPRECATION")
            vibrator.vibrate(millis)
            return
        }
        val effect = if (predefined != null && Build.VERSION.SDK_INT >= 29) {
            VibrationEffect.createPredefined(predefined)
        } else {
            VibrationEffect.createOneShot(millis, amplitude)
        }
        if (Build.VERSION.SDK_INT >= 33) {
            // Touch feedback follows the phone's own setting for it.
            vibrator.vibrate(
                effect,
                VibrationAttributes.createForUsage(VibrationAttributes.USAGE_TOUCH),
            )
        } else {
            vibrator.vibrate(effect)
        }
    }
}
