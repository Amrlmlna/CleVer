import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_micro_interactions/flutter_micro_interactions.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/clever/clever_colors.dart';
import '../../../../core/theme/clever/clever_motion.dart';
import '../../../../domain/entities/cv_template.dart';
import 'locked_overlay.dart';
import 'template_paper_hero.dart';

class TemplateGridItem extends StatelessWidget {
  final CVTemplate template;
  final String displayName;
  final String subtitle;
  final bool isSelected;
  final bool enableHero;
  final VoidCallback onTap;

  const TemplateGridItem({
    super.key,
    required this.template,
    required this.displayName,
    required this.subtitle,
    required this.isSelected,
    this.enableHero = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isEffectivelySelected = isSelected && !template.isLocked;

    return TapFeedback.scale(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: AnimatedContainer(
                duration: CleverMotion.transition,
                curve: CleverMotion.transitionCurve,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isEffectivelySelected
                      ? CleverColors.surfaceRaised
                      : CleverColors.surfaceSelected,
                  borderRadius: BorderRadius.circular(18),
                  border: isEffectivelySelected
                      ? Border.all(
                          color: CleverColors.surfaceInverse,
                          width: 2,
                        )
                      : null,
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Center(
                      child: AspectRatio(
                        aspectRatio: 794 / 1123,
                        child: TemplatePaperHero(
                          templateId: template.id,
                          imageUrl: template.thumbnailUrl,
                          enabled: enableHero && !template.isLocked,
                          child: _PaperThumbnail(
                            imageUrl: template.thumbnailUrl,
                          ),
                        ),
                      ),
                    ),
                    if (template.isLocked)
                      Positioned.fill(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: const LockedOverlay(),
                        ),
                      ),
                    if (isEffectivelySelected)
                      Positioned(
                        top: 0,
                        right: 0,
                        child: Container(
                          width: 22,
                          height: 22,
                          decoration: const BoxDecoration(
                            color: CleverColors.surfaceInverse,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.check_rounded,
                            size: 13,
                            color: Colors.white,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              displayName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.inter(
                fontSize: 14,
                height: 18 / 14,
                fontWeight: FontWeight.w600,
                color: template.isLocked
                    ? CleverColors.textSecondary
                    : CleverColors.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.inter(
                fontSize: 12,
                height: 16 / 12,
                fontWeight: FontWeight.w400,
                color: CleverColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PaperThumbnail extends StatelessWidget {
  const _PaperThumbnail({required this.imageUrl});

  final String imageUrl;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4),
        boxShadow: [
          BoxShadow(
            color: CleverColors.surfaceInverse.withValues(alpha: 0.10),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: imageUrl.isEmpty
            ? const Center(
                child: Icon(
                  Icons.description_outlined,
                  color: CleverColors.textSecondary,
                  size: 22,
                ),
              )
            : CachedNetworkImage(
                imageUrl: imageUrl,
                fit: BoxFit.cover,
                memCacheHeight: 600,
                maxHeightDiskCache: 800,
                fadeInDuration: const Duration(milliseconds: 200),
                placeholder: (context, url) =>
                    const ColoredBox(color: Colors.white),
                errorWidget: (context, url, error) => const ColoredBox(
                  color: Colors.white,
                  child: Center(
                    child: Icon(
                      Icons.description_outlined,
                      color: CleverColors.textSecondary,
                      size: 22,
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}
