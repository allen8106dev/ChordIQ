import 'package:flutter/foundation.dart';
import '../models/chord.dart';
import '../services/audio_service.dart';
import '../services/pitch_detector.dart';
import '../services/chord_detector.dart';
import '../utils/music_theory.dart';

enum DetectionMode { noteByNote, direct }

class DetectionProvider extends ChangeNotifier {
  final AudioService _audioService = AudioService();
  final PitchDetector _pitchDetector = PitchDetector();
  final ChordDetectorService _chordDetector = ChordDetectorService();

  DetectionMode _mode = DetectionMode.direct;
  bool _isDetecting = false;
  Chord? _detectedChord;
  String? _currentNote;
  List<String> _collectedNotes = [];
  String _selectedScale = 'C';
  int _transposeSemitones = 0;
  String? _errorMessage;

  // Getters
  DetectionMode get mode => _mode;
  bool get isDetecting => _isDetecting;
  Chord? get detectedChord => _detectedChord;
  String? get currentNote => _currentNote;
  List<String> get collectedNotes => _collectedNotes;
  String get selectedScale => _selectedScale;
  int get transposeSemitones => _transposeSemitones;
  String? get errorMessage => _errorMessage;

  void setMode(DetectionMode newMode) {
    _mode = newMode;
    _reset();
    notifyListeners();
  }

  void setSelectedScale(String scale) {
    _selectedScale = scale;
    _calculateTransposition();
    notifyListeners();
  }

  Future<void> startDetection() async {
    _errorMessage = null;

    bool started = await _audioService.startRecording();
    if (!started) {
      _errorMessage = 'Failed to access microphone. Please grant permission.';
      notifyListeners();
      return;
    }

    _isDetecting = true;
    notifyListeners();

    _audioService.audioStream?.listen((samples) {
      _processSamples(samples);
    });
  }

  Future<void> stopDetection() async {
    await _audioService.stopRecording();
    _isDetecting = false;
    notifyListeners();
  }

  void _processSamples(List<double> samples) {
    double? frequency = _pitchDetector.detectPitch(samples);

    if (frequency == null) return;

    String note = _pitchDetector.frequencyToNote(frequency);
    _currentNote = note;

    if (_mode == DetectionMode.direct) {
      _collectedNotes.add(note);
      if (_collectedNotes.length > 20) {
        _collectedNotes.removeAt(0);
      }

      // Detect chord from recent notes
      _detectedChord = _chordDetector.detectChord(_collectedNotes);
      _calculateTransposition();
    } else {
      // Note-by-note: user manually adds notes
      // Current note is just displayed
    }

    notifyListeners();
  }

  void addNoteManually() {
    if (_currentNote != null && !_collectedNotes.contains(_currentNote)) {
      _collectedNotes.add(_currentNote!);
      _detectedChord = _chordDetector.detectChord(_collectedNotes);
      _calculateTransposition();
      notifyListeners();
    }
  }

  void clearNotes() {
    _collectedNotes.clear();
    _detectedChord = null;
    _transposeSemitones = 0;
    notifyListeners();
  }

  void _calculateTransposition() {
    if (_detectedChord != null) {
      _transposeSemitones = MusicTheory.calculateTransposition(
        _detectedChord!.root,
        _selectedScale,
      );
    }
  }

  void _reset() {
    _detectedChord = null;
    _currentNote = null;
    _collectedNotes.clear();
    _transposeSemitones = 0;
    _errorMessage = null;
  }

  @override
  void dispose() {
    _audioService.dispose();
    super.dispose();
  }
}
