import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_micro_interactions/flutter_micro_interactions.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/services/analytics_service.dart';
import '../../../core/services/feedback_service.dart';
import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_typography.dart';
import '../../../core/utils/relative_time_formatter.dart';
import '../../../domain/entities/cover_letter.dart';

/// Recent cover letter card sitting alongside [RecentPdfCard] in the Home
/// mixed "terbaru" carousel.
class RecentCoverLetterCard extends StatelessWidget {
  const RecentCoverLetterCard({super.key, required this.letter});

  final CoverLetter letter;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return TapFeedback.scale(
      child: GestureDetector(
        onTap: () {
          CleverFeedback.tap();
          AnalyticsService().trackEvent(
            'home_recent_cover_letter_tapped',
            properties: {'has_pdf': letter.hasExportedPdf},
          );
          context.push(AppRoutes.coverLetterEditor, extra: letter);
        },
        child: Container(
          width: 205,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: CleverColors.surfaceRaised,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: CleverColors.borderSubtle),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Editorial miniature letter sheet preview
              Expanded(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: CleverColors.borderSubtle),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: CleverColors.surfaceField,
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: Text(
                              l10n.coverLetterBadge,
                              style: CleverTypography.micro.copyWith(
                                color: CleverColors.textAccent,
                              ),
                            ),
                          ),
                          const Spacer(),
                          if (letter.hasExportedPdf)
                            Text(
                              'PDF',
                              style: CleverTypography.micro.copyWith(
                                color: CleverColors.textSuccess,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        letter.subject,
                        style: CleverTypography.caption.copyWith(
                          color: CleverColors.textPrimary,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      Expanded(
                        child: Text(
                          letter.opening,
                          style: CleverTypography.micro.copyWith(
                            color: CleverColors.textSecondary,
                          ),
                          maxLines: 5,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                letter.jobTitle.isEmpty ? l10n.untitled : letter.jobTitle,
                style: CleverTypography.bodyStrong,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                [
                  if (letter.company?.isNotEmpty == true) letter.company!,
                  formatRelativeTime(letter.updatedAt, l10n),
                ].join(' · '),
                style: CleverTypography.caption.copyWith(
                  color: CleverColors.textSecondary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
