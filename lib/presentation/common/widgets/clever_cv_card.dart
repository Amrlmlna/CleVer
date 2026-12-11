import 'dart:io';

import 'package:flutter/material.dart';
import 'package:clever/l10n/generated/app_localizations.dart';

import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_dimensions.dart';
import '../../../core/theme/clever/clever_typography.dart';
import '../../../core/utils/relative_time_formatter.dart';
import '../../../core/utils/template_display_name.dart';
import '../../../domain/entities/completed_cv.dart';
import 'tinted_asset_icon.dart';

/// Completed-CV card in the new design language (Figma 704:1180): midnight
/// card, template badge over the A4 preview fading into the card, job title,
/// relative time. Shared by the home Recent PDFs carousel (fixed width) and
/// the Drafts grid (fills its cell).
///
/// The Figma mock also shows a company line — CompletedCV records carry no
/// company field, so only the job title renders.
class CleverCvCard extends StatelessWidget {
  final CompletedCV cv;

  /// Fixed width (home carousel); null fills the parent (drafts grid).
  final double? width;
  final VoidCallback? onTap;

  const CleverCvCard({super.key, required this.cv, this.width, this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final card = Container(
      width: width,
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 14),
      decoration: BoxDecoration(
        color: CleverColors.surfaceInverse,
        borderRadius: BorderRadius.circular(CleverRadius.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CleverCvPreview(cv: cv),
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
          const SizedBox(height: 4),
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
    );

    if (onTap == null) return card;
    return GestureDetector(onTap: onTap, child: card);
  }
}

class CleverCvPreview extends StatelessWidget {
  final CompletedCV cv;

  const CleverCvPreview({super.key, required this.cv});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ClipRRect(
      borderRadius: BorderRadius.circular(CleverRadius.field),
      child: AspectRatio(
        aspectRatio: 186 / 164,
        child: Container(
          color: CleverColors.surfaceSelected,
          child: Stack(
            fit: StackFit.expand,
            children: [
              // A4 preview sheet: centered, cropped at the container's
              // bottom, fading into the card like the Figma mask (704:1186).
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
                        CleverColors.surfaceSelected.withValues(alpha: 0),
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
                  constraints: const BoxConstraints(maxWidth: 130),
                  child: Text(
                    templateDisplayName(cv.templateId, l10n),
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
    );
  }
}

class _PreviewImage extends StatelessWidget {
  final CompletedCV cv;

  const _PreviewImage({required this.cv});

  @override
  Widget build(BuildContext context) {
    final thumbPath = cv.thumbnailPath;
    // Cloud/other-device records have no local thumbnail (remotePdfUrl is a
    // 15-minute signed URL — re-rendering PDFs per card is not worth it).
    final placeholder = ColoredBox(
      color: CleverColors.surfaceSelected,
      child: Center(
        child: TintedAssetIcon(
          asset: 'assets/images/home/ic_nav_draft.png',
          color: CleverColors.textPrimary.withValues(alpha: 0.35),
          size: 32,
        ),
      ),
    );
    if (thumbPath == null || thumbPath.isEmpty) return placeholder;
    return Image.file(
      File(thumbPath),
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => placeholder,
    );
  }
}
