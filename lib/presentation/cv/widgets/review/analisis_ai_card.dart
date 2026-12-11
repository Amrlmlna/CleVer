import 'package:flutter/material.dart';

import '../../../../core/theme/clever/clever_colors.dart';
import '../../../../core/theme/clever/clever_dimensions.dart';
import '../../../../core/theme/clever/clever_typography.dart';
import '../../../../domain/entities/tailor_analysis.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// The plum "analisis ai" card at the top of the review screen (staging
/// 777:927 / 778:1016): score badge, label, one-line verdict, open arrow.
/// The score is counted client-side from the requirement checks — the
/// backend model only carries the check list. Tap reopens the analysis
/// sheet (wired with the sheet itself; null = visual only).
class AnalisisAiCard extends StatelessWidget {
  const AnalisisAiCard({super.key, required this.analysis, this.onTap});

  final TailorAnalysis analysis;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final total = analysis.requirementChecks.length;
    final met = analysis.requirementChecks.where((c) => c.isMet).length;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 16, 15, 22),
        decoration: BoxDecoration(
          color: CleverColors.bgAi,
          borderRadius: BorderRadius.circular(CleverRadius.card),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.fromLTRB(11, 2, 14, 2),
                        decoration: BoxDecoration(
                          color: CleverColors.surfaceOnDark,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          '$met/$total',
                          style: CleverTypography.h4.copyWith(
                            color: CleverColors.bgAi,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Text(
                        l10n.aiAnalysisTitle,
                        style: CleverTypography.label.copyWith(
                          color: CleverColors.surfaceOnDark,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l10n.aiAnalysisScoreSentence(met, total),
                    style: CleverTypography.h4.copyWith(
                      color: CleverColors.surfaceOnDark,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Icon(
                Icons.north_east_rounded,
                size: 21,
                color: CleverColors.surfaceOnDark,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
