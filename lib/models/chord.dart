class Chord {
  final String root;
  final String quality;
  final List<String> notes;
  final double confidence;

  Chord({
    required this.root,
    required this.quality,
    required this.notes,
    required this.confidence,
  });

  String get fullName => '$root$quality';

  @override
  String toString() => fullName;
}
