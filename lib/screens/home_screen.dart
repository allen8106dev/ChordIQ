import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/detection_provider.dart';
import '../widgets/mode_selector.dart';
import '../widgets/chord_display.dart';
import '../widgets/scale_selector.dart';
import '../utils/constants.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => DetectionProvider(),
      child: const _HomeScreenContent(),
    );
  }
}

class _HomeScreenContent extends StatelessWidget {
  const _HomeScreenContent({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: Text(
          AppConstants.appName,
          style: TextStyle(
            color: AppColors.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Consumer<DetectionProvider>(
          builder: (context, provider, child) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Mode Selector
                  ModeSelector(
                    currentMode: provider.mode,
                    onModeChanged: (mode) => provider.setMode(mode),
                  ),

                  const SizedBox(height: 24),

                  // Error Message
                  if (provider.errorMessage != null)
                    Container(
                      padding: const EdgeInsets.all(12),
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: AppColors.error.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.error),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.error_outline, color: AppColors.error),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              provider.errorMessage!,
                              style: TextStyle(color: AppColors.error),
                            ),
                          ),
                        ],
                      ),
                    ),

                  // Control Buttons
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: provider.isDetecting
                              ? () => provider.stopDetection()
                              : () => provider.startDetection(),
                          icon: Icon(
                            provider.isDetecting ? Icons.stop : Icons.mic,
                          ),
                          label: Text(
                            provider.isDetecting ? 'Stop' : 'Start Detection',
                            style: const TextStyle(fontSize: 16),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: provider.isDetecting
                                ? AppColors.error
                                : AppColors.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                      if (provider.mode == DetectionMode.noteByNote) ...[
                        const SizedBox(width: 12),
                        ElevatedButton(
                          onPressed: provider.isDetecting
                              ? () => provider.addNoteManually()
                              : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.accent,
                            foregroundColor: Colors.black,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 16,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text('Add Note'),
                        ),
                      ],
                    ],
                  ),

                  if (provider.collectedNotes.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: TextButton.icon(
                        onPressed: () => provider.clearNotes(),
                        icon: const Icon(Icons.clear),
                        label: const Text('Clear Notes'),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.textSecondary,
                        ),
                      ),
                    ),

                  const SizedBox(height: 24),

                  // Two Column Layout
                  LayoutBuilder(
                    builder: (context, constraints) {
                      if (constraints.maxWidth > 600) {
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: ChordDisplay(
                                chord: provider.detectedChord,
                                currentNote: provider.currentNote,
                                collectedNotes: provider.collectedNotes,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: ScaleSelector(
                                selectedScale: provider.selectedScale,
                                transposeSemitones: provider.transposeSemitones,
                                onScaleChanged: (scale) =>
                                    provider.setSelectedScale(scale),
                              ),
                            ),
                          ],
                        );
                      } else {
                        return Column(
                          children: [
                            ChordDisplay(
                              chord: provider.detectedChord,
                              currentNote: provider.currentNote,
                              collectedNotes: provider.collectedNotes,
                            ),
                            const SizedBox(height: 16),
                            ScaleSelector(
                              selectedScale: provider.selectedScale,
                              transposeSemitones: provider.transposeSemitones,
                              onScaleChanged: (scale) =>
                                  provider.setSelectedScale(scale),
                            ),
                          ],
                        );
                      }
                    },
                  ),

                  const SizedBox(height: 24),

                  // Instructions
                  _buildInstructions(provider.mode),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildInstructions(DetectionMode mode) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.accent.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.lightbulb_outline, color: AppColors.accent, size: 20),
              const SizedBox(width: 8),
              Text(
                'How to use',
                style: TextStyle(
                  color: AppColors.accent,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (mode == DetectionMode.direct)
            Text(
              '1. Tap "Start Detection"\n'
                  '2. Play your chord on your instrument\n'
                  '3. The app will automatically detect it\n'
                  '4. Select your target scale to see transpose amount',
              style: TextStyle(color: AppColors.textSecondary, height: 1.5),
            )
          else
            Text(
              '1. Tap "Start Detection"\n'
                  '2. Play one note at a time\n'
                  '3. Tap "Add Note" for each note\n'
                  '4. The chord will be detected from collected notes\n'
                  '5. Select target scale to see transpose amount',
              style: TextStyle(color: AppColors.textSecondary, height: 1.5),
            ),
        ],
      ),
    );
  }
}
