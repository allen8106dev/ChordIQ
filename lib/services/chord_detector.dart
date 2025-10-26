import '../models/chord.dart';
import '../utils/music_theory.dart';

class ChordDetectorService {
  Chord? detectChord(List<String> notes) {
    if (notes.isEmpty) return null;

    // Remove duplicates and sort
    Set<String> uniqueNotes = notes.toSet();
    if (uniqueNotes.length < 2) return null;

    // Try each note as root
    for (String potentialRoot in uniqueNotes) {
      Chord? chord = _tryRoot(potentialRoot, uniqueNotes.toList());
      if (chord != null) return chord;
    }

    return null;
  }

  Chord? _tryRoot(String root, List<String> notes) {
    int rootIndex = MusicTheory.noteNames.indexOf(root);

    // Convert notes to intervals
    List<int> intervals = notes.map((note) {
      int noteIndex = MusicTheory.noteNames.indexOf(note);
      int interval = (noteIndex - rootIndex) % 12;
      return interval;
    }).toList()..sort();

    // Match against known chord types
    for (var entry in MusicTheory.chordIntervals.entries) {
      List<int> chordPattern = entry.value;
      if (_matchesPattern(intervals, chordPattern)) {
        return Chord(
          root: root,
          quality: entry.key,
          notes: notes,
          confidence: 0.85,
        );
      }
    }

    return null;
  }

  bool _matchesPattern(List<int> intervals, List<int> pattern) {
    if (intervals.length < pattern.length) return false;

    for (int i = 0; i < pattern.length; i++) {
      if (!intervals.contains(pattern[i])) return false;
    }
    return true;
  }
}
