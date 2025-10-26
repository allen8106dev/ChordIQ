import 'dart:async';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/services.dart';

class AudioService {
  static const EventChannel _audioChannel =
  EventChannel('chord_detector/audio_stream');

  StreamController<List<double>>? _audioStreamController;
  StreamSubscription? _audioSubscription;
  bool _isRecording = false;

  Future<bool> requestPermission() async {
    final status = await Permission.microphone.request();
    return status.isGranted;
  }

  Future<bool> startRecording() async {
    if (_isRecording) return false;

    bool hasPermission = await requestPermission();
    if (!hasPermission) return false;

    try {
      _audioStreamController = StreamController<List<double>>.broadcast();

      // Listen to native audio stream
      _audioSubscription = _audioChannel
          .receiveBroadcastStream()
          .listen((dynamic data) {
        if (data is List) {
          // Convert to List<double>
          List<double> samples = data.map((e) => e as double).toList();
          _audioStreamController?.add(samples);
        }
      }, onError: (error) {
        print('Audio stream error: $error');
      });

      _isRecording = true;
      return true;
    } catch (e) {
      print('Error starting recording: $e');
      return false;
    }
  }

  Future<void> stopRecording() async {
    if (!_isRecording) return;

    await _audioSubscription?.cancel();
    await _audioStreamController?.close();

    _isRecording = false;
    _audioSubscription = null;
  }

  Stream<List<double>>? get audioStream => _audioStreamController?.stream;

  void dispose() {
    stopRecording();
  }
}
