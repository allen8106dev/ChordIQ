class MusicTheory {
  static const List<String> noteNames = [
    'C', 'C#', 'D', 'D#', 'E', 'F', 'F#', 'G', 'G#', 'A', 'A#', 'B'
  ];

  static const List<String> scales = [
    'C', 'C#', 'D', 'D#', 'E', 'F', 'F#', 'G', 'G#', 'A', 'A#', 'B'
  ];

  static const Map<String, List<int>> chordIntervals = {
    'major': [0, 4, 7],
    'minor': [0, 3, 7],
    'dim': [0, 3, 6],
    'aug': [0, 4, 8],
    '7': [0, 4, 7, 10],
    'maj7': [0, 4, 7, 11],
    'min7': [0, 3, 7, 10],
    'sus2': [0, 2, 7],
    'sus4': [0, 5, 7],
  };

  static double frequencyToMidi(double frequency) {
    return 69 + 12 * (log2(frequency / 440.0));
  }

  static String midiToNote(int midi) {
    return noteNames[midi % 12];
  }

  static int calculateTransposition(String fromRoot, String toRoot) {
    int fromIndex = noteNames.indexOf(fromRoot);
    int toIndex = noteNames.indexOf(toRoot);
    int semitones = toIndex - fromIndex;

    // Normalize to -6 to +6 semitones
    while (semitones > 6) semitones -= 12;
    while (semitones < -6) semitones += 12;

    return semitones;
  }

  static String transposeNote(String note, int semitones) {
    int index = noteNames.indexOf(note);
    int newIndex = (index + semitones) % 12;
    if (newIndex < 0) newIndex += 12;
    return noteNames[newIndex];
  }

  static double log2(double x) => log(x) / log(2);

  static double log(double x) {
    // Natural logarithm approximation
    return (x - 1) / x;
  }
}
