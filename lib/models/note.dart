class Note {
  final String name;
  final int midiNumber;
  final double frequency;

  Note({
    required this.name,
    required this.midiNumber,
    required this.frequency,
  });

  @override
  String toString() => name;
}
