import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_micro_interactions/flutter_micro_interactions.dart';

import '../../../../core/theme/clever/clever_colors.dart';
import '../../../../core/theme/clever/clever_dimensions.dart';
import '../../../../core/theme/clever/clever_motion.dart';
import '../../../../core/theme/clever/clever_typography.dart';
import '../../../../domain/entities/cv_template.dart';
import 'locked_overlay.dart';

class TemplateGridItem extends StatelessWidget {
  final CVTemplate template;
  final bool isSelected;
  final VoidCallback onTap;

  const TemplateGridItem({
    super.key,
    required this.template,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isEffectivelySelected = isSelected && !template.isLocked;
    final innerRadius = isEffectivelySelected
        ? CleverRadius.card - 3
        : CleverRadius.card - 1;

    return TapFeedback.scale(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: AnimatedContainer(
                duration: CleverMotion.transition,
                curve: CleverMotion.transitionCurve,
                padding: EdgeInsets.all(isEffectivelySelected ? 3 : 0),
                decoration: BoxDecoration(
                  color: isEffectivelySelected
                      ? CleverColors.surfaceInverse
                      : (template.isLocked
                            ? CleverColors.surfaceSelected
                            : CleverColors.surfaceRaised),
                  borderRadius: BorderRadius.circular(CleverRadius.card),
                  border: Border.all(
                    color: isEffectivelySelected
                        ? CleverColors.surfaceInverse
                        : CleverColors.borderSubtle,
                    width: isEffectivelySelected
                        ? 1.5
                        : CleverStrokes.hairline,
                  ),
                  boxShadow: isEffectivelySelected
                      ? const [
                          BoxShadow(
                            color: Color(0x1A282B4A),
                            blurRadius: 14,
                            offset: Offset(0, 6),
                          ),
                        ]
                      : null,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(innerRadius),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CachedNetworkImage(
                        imageUrl: template.thumbnailUrl,
                        cacheKey: template.id,
                        fit: BoxFit.cover,
                        memCacheHeight: 600,
                        maxHeightDiskCache: 800,
                        fadeInDuration: const Duration(milliseconds: 200),
                        placeholder: (context, url) => const DecoratedBox(
                          decoration: BoxDecoration(
                            color: CleverColors.surfaceSelected,
                          ),
                        ),
                        errorWidget: (context, url, error) => const DecoratedBox(
                          decoration: BoxDecoration(
                            color: CleverColors.surfaceSelected,
                          ),
                          child: Center(
                            child: Icon(
                              Icons.description_outlined,
                              color: CleverColors.textSecondary,
                              size: 24,
                            ),
                          ),
                        ),
                      ),
                      if (template.isLocked)
                        LockedOverlay(isPremium: template.isPremium),
                      if (isEffectivelySelected)
                        Positioned(
                          top: 10,
                          right: 10,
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
                              color: CleverColors.textOnDark,
                            ),
                          ),
                        ),
                      if (template.supportsPhoto)
                        const Positioned(
                          bottom: 10,
                          right: 10,
                          child: _PhotoIconBadge(),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              template.name,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: CleverTypography.labelWeight(
                isEffectivelySelected ? FontWeight.w600 : FontWeight.w500,
              ).copyWith(
                color: template.isLocked
                    ? CleverColors.textSecondary
                    : CleverColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PhotoIconBadge extends StatelessWidget {
  const _PhotoIconBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        color: CleverColors.bgCanvas,
        shape: BoxShape.circle,
        border: Border.all(
          color: CleverColors.borderSubtle,
          width: CleverStrokes.hairline,
        ),
      ),
      child: const Icon(
        Icons.photo_camera_outlined,
        size: 11,
        color: CleverColors.textPrimary,
      ),
    );
  }
}
