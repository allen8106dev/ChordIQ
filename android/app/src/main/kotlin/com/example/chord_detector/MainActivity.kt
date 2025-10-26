package com.example.chord_detector

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob

class MainActivity: FlutterActivity() {
    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Main)
    private lateinit var audioCapture: AudioCapture

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        audioCapture = AudioCapture(scope)

        EventChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "chord_detector/audio_stream"
        ).setStreamHandler(audioCapture)
    }
}
