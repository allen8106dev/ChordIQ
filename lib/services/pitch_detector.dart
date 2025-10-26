import 'dart:math';
import '../utils/music_theory.dart';

class PitchDetector {
  final int sampleRate;
  List<double> _buffer = [];

  PitchDetector({this.sampleRate = 44100});

  double? detectPitch(List<double> samples) {
    // Accumulate samples in buffer
    _buffer.addAll(samples);

    // Keep only last 4096 samples
    if (_buffer.length > 4096) {
      _buffer = _buffer.sublist(_buffer.length - 4096);
    }

    if (_buffer.length < 2048) return null;

    // Check if signal is loud enough
    double rms = _calculateRMS(_buffer);
    if (rms < 0.01) return null; // Too quiet

    // Use autocorrelation for pitch detection
    double frequency = _autocorrelation(_buffer);

    if (frequency < 80 || frequency > 1200) return null;

    return frequency;
  }

  double _calculateRMS(List<double> samples) {
    double sum = 0;
    for (double sample in samples) {
      sum += sample * sample;
    }
    return sqrt(sum / samples.length);
  }

  double _autocorrelation(List<double> samples) {
    int n = samples.length;
    int maxLag = n ~/ 2;

    List<double> autocorr = List.filled(maxLag, 0.0);

    // Calculate autocorrelation
    for (int lag = 0; lag < maxLag; lag++) {
      double sum = 0;
      for (int i = 0; i < n - lag; i++) {
        sum += samples[i] * samples[i + lag];
      }
      autocorr[lag] = sum;
    }

    // Normalize
    double max = autocorr[0];
    if (max > 0) {
      for (int i = 0; i < maxLag; i++) {
        autocorr[i] /= max;
      }
    }

    // Find first peak after minimum
    int minLag = (sampleRate / 1200).round(); // Minimum for 1200 Hz
    int maxLagSearch = (sampleRate / 80).round(); // Maximum for 80 Hz

    double peakValue = 0;
    int peakIndex = minLag;

    for (int i = minLag; i < min(maxLagSearch, maxLag - 1); i++) {
      if (autocorr[i] > peakValue &&
          autocorr[i] > autocorr[i - 1] &&
          autocorr[i] > autocorr[i + 1] &&
          autocorr[i] > 0.3) { // Threshold for clear peak
        peakValue = autocorr[i];
        peakIndex = i;
      }
    }

    if (peakValue < 0.3) return 0;

    return sampleRate / peakIndex;
  }

  String frequencyToNote(double frequency) {
    double midi = MusicTheory.frequencyToMidi(frequency);
    int midiRounded = midi.round();
    return MusicTheory.midiToNote(midiRounded);
  }
}
