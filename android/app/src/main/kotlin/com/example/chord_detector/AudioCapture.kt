package com.example.chord_detector

import android.media.AudioFormat
import android.media.AudioRecord
import android.media.MediaRecorder
import io.flutter.plugin.common.EventChannel
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import java.nio.ByteBuffer
import java.nio.ByteOrder

class AudioCapture(private val scope: CoroutineScope) : EventChannel.StreamHandler {
    private var audioRecord: AudioRecord? = null
    private var isRecording = false
    private val sampleRate = 44100
    private val channelConfig = AudioFormat.CHANNEL_IN_MONO
    private val audioFormat = AudioFormat.ENCODING_PCM_16BIT
    private val bufferSize = AudioRecord.getMinBufferSize(sampleRate, channelConfig, audioFormat) * 2

    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        startRecording(events)
    }

    override fun onCancel(arguments: Any?) {
        stopRecording()
    }

    private fun startRecording(events: EventChannel.EventSink?) {
        try {
            audioRecord = AudioRecord(
                MediaRecorder.AudioSource.MIC,
                sampleRate,
                channelConfig,
                audioFormat,
                bufferSize
            )

            audioRecord?.startRecording()
            isRecording = true

            scope.launch {
                withContext(Dispatchers.IO) {
                    val buffer = ByteArray(bufferSize)

                    while (isRecording) {
                        val read = audioRecord?.read(buffer, 0, buffer.size) ?: 0

                        if (read > 0) {
                            // Convert bytes to doubles
                            val doubles = bytesToDoubles(buffer, read)
                            withContext(Dispatchers.Main) {
                                events?.success(doubles)
                            }
                        }
                    }
                }
            }
        } catch (e: Exception) {
            events?.error("RECORDING_ERROR", e.message, null)
        }
    }

    private fun stopRecording() {
        isRecording = false
        audioRecord?.stop()
        audioRecord?.release()
        audioRecord = null
    }

    private fun bytesToDoubles(bytes: ByteArray, length: Int): List<Double> {
        val doubles = mutableListOf<Double>()
        val byteBuffer = ByteBuffer.wrap(bytes, 0, length).order(ByteOrder.LITTLE_ENDIAN)

        while (byteBuffer.hasRemaining() && byteBuffer.remaining() >= 2) {
            val sample = byteBuffer.short.toInt()
            doubles.add(sample / 32768.0)
        }

        return doubles
    }
}
