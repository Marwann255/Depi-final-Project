import 'package:flutter/material.dart';
import 'package:pharoh_lense/core/router/route_name.dart';
import 'package:pharoh_lense/core/service/artifact_repository.dart';
import 'package:pharoh_lense/core/service/recognizer.dart';
import 'package:pharoh_lense/core/utils/buildcontext_extensions.dart';

class ResultView extends StatelessWidget {
  const ResultView({
    super.key,
    required this.results,
    this.artifactLookup = ArtifactRepository.byId,
  });

  final List<RecMatch> results;
  final Map<String, dynamic>? Function(int id) artifactLookup;

  static const double kHigh = 0.80;
  static const double kLow = 0.55;
  static const double kMargin = 0.05;

  String get _confidenceLabel {
    final top = results.first;
    final gap = results.length > 1 ? top.score - results[1].score : 1.0;
    if (top.score >= kHigh && gap >= kMargin) return 'Confident match';
    if (top.score >= kLow) return 'Probable match';
    return 'Weak match - this may not be in the collection';
  }

  @override
  Widget build(BuildContext context) {
    if (results.isEmpty) return const SizedBox.shrink();
    final top = results.first;
    final artifact = artifactLookup(top.id);
    if (artifact == null) return const SizedBox.shrink();
    final data = SheetData.fromArtifact(artifact, top.score);
    final weak = _confidenceLabel.startsWith('Weak');
    final colors = context.colors;

    return Card(
      color: colors.surfaceCard,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              data.title,
              style: TextStyle(
                color: colors.primary,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _confidenceLabel,
              style: TextStyle(
                color: weak ? colors.warning : colors.textSecondary,
                fontSize: 13,
              ),
            ),
            for (final entry in data.cards.entries)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 90,
                      child: Text(
                        entry.key,
                        style: TextStyle(color: colors.primary, fontSize: 13),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        entry.value,
                        style: TextStyle(
                          color: colors.textPrimary,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => Navigator.pushNamed(
                context,
                RouteName.chatbot,
                arguments: {'id': top.id, 'score': top.score},
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.primary,
                foregroundColor: colors.onPrimary,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(
                    'assets/icons/Botx3.png',
                    width: 24,
                    height: 24,
                    color: colors.onPrimary,
                  ),
                  const SizedBox(width: 8),
                  const Text('Chat with AI assistant'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
