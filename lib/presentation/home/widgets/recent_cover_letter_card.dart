import 'dart:io';

import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_micro_interactions/flutter_micro_interactions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/services/analytics_service.dart';
import '../../../core/services/feedback_service.dart';
import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_dimensions.dart';
import '../../../core/theme/clever/clever_typography.dart';
import '../../../core/utils/relative_time_formatter.dart';
import '../../../domain/entities/cover_letter.dart';
import '../../cover_letter/utils/cover_letter_actions.dart';

/// Recent cover letter card sitting alongside [RecentPdfCard] in the Home
/// mixed "terbaru" carousel. Uses the rendered A4 PDF thumbnail matching
/// [CleverCvPreview] and supports hold (long-press) actions.
class RecentCoverLetterCard extends ConsumerWidget {
  const RecentCoverLetterCard({super.key, required this.letter});

  final CoverLetter letter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final hasLocalPdf =
        letter.pdfPath != null && letter.pdfPath!.isNotEmpty;
    final isCloudOnly = letter.hasExportedPdf && !hasLocalPdf;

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
        onLongPress: () => showCoverLetterActions(context, ref, letter),
        child: Container(
          width: 205,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: CleverColors.surfaceRaised,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: CleverColors.borderSubtle),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Flexible(
                child: Center(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(CleverRadius.field),
                    child: AspectRatio(
                      aspectRatio: 186 / 164,
                      child: Container(
                        color: CleverColors.surfaceSelected,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Positioned(
                              top: 45,
                              left: 17,
                              right: 17,
                              child: AspectRatio(
                                aspectRatio: 595 / 842,
                                child: _CoverLetterThumbImage(letter: letter),
                              ),
                            ),
                            Align(
                              alignment: Alignment.bottomCenter,
                              child: Container(
                                height: 40,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      CleverColors.surfaceSelected.withValues(
                                        alpha: 0,
                                      ),
                                      CleverColors.surfaceSelected,
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              top: 10,
                              left: 8,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: CleverColors.borderSubtle,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                constraints: const BoxConstraints(
                                  maxWidth: 130,
                                ),
                                child: Text(
                                  l10n.coverLetterBadge,
                                  style: CleverTypography.microWeight(
                                    FontWeight.w600,
                                  ).copyWith(color: CleverColors.textPrimary),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 6),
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
                  if (isCloudOnly) l10n.workspaceInCloud,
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

class _CoverLetterThumbImage extends StatelessWidget {
  const _CoverLetterThumbImage({required this.letter});

  final CoverLetter letter;

  @override
  Widget build(BuildContext context) {
    final placeholder = const _PaperSkeletonSheet();
    final thumbPath = letter.thumbnailPath;
    if (thumbPath == null || thumbPath.isEmpty) return placeholder;
    return Image.file(
      File(thumbPath),
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => placeholder,
    );
  }
}

/// Clean miniature A4 sheet shown when a cover letter has not yet been
/// exported to a local PDF (or synced from another device without a thumb).
class _PaperSkeletonSheet extends StatelessWidget {
  const _PaperSkeletonSheet();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(3),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14282B4A),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 48,
              height: 4,
              decoration: BoxDecoration(
                color: CleverColors.textPrimary.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Center(
            child: Container(
              width: 64,
              height: 2,
              color: CleverColors.borderSubtle,
            ),
          ),
          const SizedBox(height: 8),
          Container(height: 1, color: CleverColors.borderSubtle),
          const SizedBox(height: 10),
          _bar(0.45, alpha: 0.35),
          const SizedBox(height: 8),
          _bar(1.0),
          const SizedBox(height: 4),
          _bar(0.92),
          const SizedBox(height: 4),
          _bar(0.75),
          const SizedBox(height: 9),
          _bar(0.96),
          const SizedBox(height: 4),
          _bar(0.88),
          const SizedBox(height: 4),
          _bar(0.62),
        ],
      ),
    );
  }

  Widget _bar(double widthFactor, {double alpha = 0.18}) =>
      FractionallySizedBox(
        widthFactor: widthFactor,
        child: Container(
          height: 3,
          decoration: BoxDecoration(
            color: CleverColors.textPrimary.withValues(alpha: alpha),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      );
}
