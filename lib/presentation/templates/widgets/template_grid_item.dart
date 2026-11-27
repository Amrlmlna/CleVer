import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../domain/entities/cv_template.dart';
import '../../../../core/theme/clever/clever_colors.dart';
import '../../../../core/theme/clever/clever_dimensions.dart';
import '../../../../core/theme/clever/clever_typography.dart';
import './locked_overlay.dart';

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
    return GestureDetector(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: isSelected
                    ? CleverColors.surfaceInverse
                    : CleverColors.surfaceSelected,
                borderRadius: BorderRadius.circular(CleverRadius.card),
                border: Border.all(
                  color: isSelected
                      ? CleverColors.surfaceInverse
                      : CleverColors.borderSubtle,
                  width: CleverStrokes.hairline,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(CleverRadius.card - 3),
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
                      placeholder: (context, url) => const Center(
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: CleverColors.surfaceInverse,
                        ),
                      ),
                      errorWidget: (context, url, error) => const Center(
                        child: Icon(
                          Icons.error_outline,
                          color: CleverColors.textDanger,
                        ),
                      ),
                    ),
                    if (template.supportsPhoto)
                      const Positioned(
                        top: 8,
                        right: 8,
                        child: _PhotoIconBadge(),
                      ),
                    if (template.isLocked)
                      LockedOverlay(isPremium: template.isPremium),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          _TemplateNameLabel(
            name: template.name,
            isSelected: isSelected,
            isPremium: template.isPremium,
          ),
        ],
      ),
    );
  }
}

class _PhotoIconBadge extends StatelessWidget {
  const _PhotoIconBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: CleverColors.bgCanvas.withValues(alpha: 0.9),
        shape: BoxShape.circle,
      ),
      child: const Icon(
        Icons.add_a_photo_outlined,
        size: 10,
        color: CleverColors.textPrimary,
      ),
    );
  }
}

class _TemplateNameLabel extends StatelessWidget {
  const _TemplateNameLabel({
    required this.name,
    required this.isSelected,
    required this.isPremium,
  });

  final String name;
  final bool isSelected;
  final bool isPremium;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Flexible(
          child: Text(
            name,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: CleverTypography.labelWeight(
              isSelected ? FontWeight.w600 : FontWeight.w400,
            ).copyWith(
              color: isSelected
                  ? CleverColors.textPrimary
                  : CleverColors.textSecondary,
            ),
          ),
        ),
        if (isPremium) ...[
          const SizedBox(width: 4),
          const Icon(
            Icons.star_rounded,
            size: 12,
            color: CleverColors.textAccent,
          ),
        ],
      ],
    );
  }
}
