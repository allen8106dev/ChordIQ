import 'package:flutter/material.dart';
import '../models/chord.dart';
import '../utils/constants.dart';

class ChordDisplay extends StatelessWidget {
  final Chord? chord;
  final String? currentNote;
  final List<String> collectedNotes;

  const ChordDisplay({
    Key? key,
    this.chord,
    this.currentNote,
    required this.collectedNotes,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primary.withOpacity(0.3), width: 2),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.2),
            blurRadius: 20,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Detected Chord',
            style: TextStyle(
              color: AppColors.accent,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          if (chord != null)
            Text(
              chord!.fullName,
              style: TextStyle(
                color: AppColors.primary,
                fontSize: 48,
                fontWeight: FontWeight.bold,
              ),
            )
          else
            Text(
              'No chord detected',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 24,
              ),
            ),
          const SizedBox(height: 16),
          if (currentNote != null)
            Text(
              'Current Note: $currentNote',
              style: TextStyle(
                color: AppColors.secondary,
                fontSize: 16,
              ),
            ),
          if (collectedNotes.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              'Notes: ${collectedNotes.join(", ")}',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
