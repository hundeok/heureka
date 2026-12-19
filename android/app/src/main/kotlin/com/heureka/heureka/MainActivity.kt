package com.heureka.heureka

import android.media.AudioAttributes
import android.media.SoundPool
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var soundPool: SoundPool? = null
    private val loadedSounds = HashMap<String, Int>()

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        val attributes = AudioAttributes.Builder()
            .setUsage(AudioAttributes.USAGE_GAME)
            .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
            .build()
        soundPool = SoundPool.Builder()
            .setMaxStreams(6)
            .setAudioAttributes(attributes)
            .build()

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.heureka/audio")
            .setMethodCallHandler { call, result ->
                if (call.method == "play") {
                    val asset = call.argument<String>("asset")
                    val volume = (call.argument<Double>("volume") ?: 0.65).toFloat().coerceIn(0f, 1f)
                    if (!asset.isNullOrEmpty()) {
                        playAsset(asset, volume)
                    }
                    result.success(true)
                } else {
                    result.notImplemented()
                }
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.heureka/share")
            .setMethodCallHandler { call, result ->
                if (call.method == "shareImage") {
                    // Android FileProvider sharing will be enabled in Pass 13; return false
                    // so Flutter cleanly falls back to clipboard share summary.
                    result.success(false)
                } else {
                    result.notImplemented()
                }
            }
    }

    private fun playAsset(assetPath: String, volume: Float) {
        val pool = soundPool ?: return
        val existingId = loadedSounds[assetPath]
        if (existingId != null) {
            pool.play(existingId, volume, volume, 1, 0, 1.0f)
            return
        }
        try {
            val afd = assets.openFd("flutter_assets/$assetPath")
            val soundId = pool.load(afd, 1)
            afd.close()
            loadedSounds[assetPath] = soundId
            pool.setOnLoadCompleteListener { sp, loadedId, status ->
                if (status == 0 && loadedId == soundId) {
                    sp.play(loadedId, volume, volume, 1, 0, 1.0f)
                }
            }
        } catch (_: Exception) {
            // Best-effort acoustic playback; never interrupt UI.
        }
    }

    override fun onDestroy() {
        soundPool?.release()
        soundPool = null
        loadedSounds.clear()
        super.onDestroy()
    }
}
