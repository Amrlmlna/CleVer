import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_micro_interactions/flutter_micro_interactions.dart';
import 'package:clever/l10n/generated/app_localizations.dart';

import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_dimensions.dart';
import '../../../core/theme/clever/clever_typography.dart';
import '../../../core/services/analytics_service.dart';
import '../../../core/utils/relative_time_formatter.dart';
import '../../../domain/entities/completed_cv.dart';
import '../../common/widgets/tinted_asset_icon.dart';
import '../../drafts/utils/completed_cv_tap_handler.dart';

/// Recent PDFs card (Figma 704:1180): template badge over the A4 preview,
/// job title, relative time. Tap opens the PDF (system viewer; cloud-only
/// records go through the confirm-download flow).
///
/// The Figma mock also shows a company line — CompletedCV records carry no
/// company field, so only the job title renders today.
class RecentPdfCard extends ConsumerWidget {
  final CompletedCV cv;

  const RecentPdfCard({super.key, required this.cv});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;

    return TapFeedback.scale(
      child: GestureDetector(
        onTap: () {
          AnalyticsService().trackRecentPdfCardTapped(cvId: cv.id);
          handleCompletedCVTap(context, ref, cv);
        },
        child: Container(
          width: 205,
          height: 264,
          padding: const EdgeInsets.only(
            top: 11,
            left: 10,
            right: 9,
            bottom: 31,
          ),
          decoration: BoxDecoration(
            color: CleverColors.surfaceInverse,
            borderRadius: BorderRadius.circular(CleverRadius.card),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Preview(cv: cv),
              const SizedBox(height: 8),
              Expanded(
                child: Text(
                  cv.jobTitle.isNotEmpty ? cv.jobTitle : l10n.untitled,
                  style: CleverTypography.bodyStrong.copyWith(
                    color: CleverColors.textOnInverse,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: Opacity(
                  opacity: 0.62,
                  child: Text(
                    formatRelativeTime(cv.generatedAt, l10n),
                    style: CleverTypography.microWeight(
                      FontWeight.w600,
                    ).copyWith(color: CleverColors.textOnInverse),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Preview extends StatelessWidget {
  final CompletedCV cv;

  const _Preview({required this.cv});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(CleverRadius.field),
      child: Container(
        height: 172,
        color: CleverColors.surfaceSelected,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // A4 preview sheet: centered, cropped at the container's bottom,
            // fading into the card like the Figma mask (704:1186).
            Positioned(
              top: 45,
              left: 17,
              right: 17,
              child: AspectRatio(
                aspectRatio: 595 / 842,
                child: _PreviewImage(cv: cv),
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
                      CleverColors.textOnInverse.withValues(alpha: 0),
                      CleverColors.textOnInverse,
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              top: 10,
              left: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: CleverColors.borderSubtle,
                  borderRadius: BorderRadius.circular(20),
                ),
                constraints: const BoxConstraints(maxWidth: 130),
                child: Text(
                  cv.templateId,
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
    );
  }
}

class _PreviewImage extends StatelessWidget {
  final CompletedCV cv;

  const _PreviewImage({required this.cv});

  @override
  Widget build(BuildContext context) {
    final thumbPath = cv.thumbnailPath;
    if (thumbPath != null && File(thumbPath).existsSync()) {
      return Image.file(File(thumbPath), fit: BoxFit.cover);
    }
    // Cloud/other-device records have no local thumbnail (remotePdfUrl is a
    // 15-minute signed URL — re-rendering PDFs per card is not worth it).
    return ColoredBox(
      color: CleverColors.surfaceSelected,
      child: Center(
        child: TintedAssetIcon(
          asset: 'assets/images/home/ic_nav_draft.png',
          color: CleverColors.textPrimary.withValues(alpha: 0.35),
          size: 32,
        ),
      ),
    );
  }
}
