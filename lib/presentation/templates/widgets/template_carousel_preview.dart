import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/clever/clever_colors.dart';
import 'template_paper_hero.dart';

/// Borderless studio A4 preview carousel inside `HeroStage` with elevated
/// active paper, Hero morph support, and tap-to-zoom trigger.
class TemplateCarouselPreview extends StatelessWidget {
  final String templateId;
  final List<String> previewUrls;
  final String thumbnailUrl;
  final bool supportsPhoto;
  final bool usePhoto;
  final PageController pageController;
  final Function(int) onPageChanged;
  final VoidCallback? onTapPreview;

  const TemplateCarouselPreview({
    super.key,
    required this.templateId,
    required this.previewUrls,
    required this.thumbnailUrl,
    required this.supportsPhoto,
    required this.usePhoto,
    required this.pageController,
    required this.onPageChanged,
    this.onTapPreview,
  });

  @override
  Widget build(BuildContext context) {
    final itemCount = previewUrls.isEmpty ? 1 : previewUrls.length;
    final activeIndex =
        supportsPhoto && previewUrls.length > 1 && usePhoto ? 1 : 0;

    return PageView.builder(
      controller: pageController,
      itemCount: itemCount,
      onPageChanged: onPageChanged,
      clipBehavior: Clip.none,
      itemBuilder: (context, index) {
        final imageUrl = previewUrls.isEmpty ? thumbnailUrl : previewUrls[index];
        final isActivePage = index == activeIndex;

        return AnimatedBuilder(
          animation: pageController,
          builder: (context, child) {
            final currentPage = pageController.hasClients
                ? (pageController.page ??
                      pageController.initialPage.toDouble())
                : activeIndex.toDouble();
            final distance = (currentPage - index).abs().clamp(0.0, 1.0);
            final scale = 1.0 - (0.14 * distance);
            final opacity = 1.0 - (0.45 * distance);

            return Opacity(
              opacity: opacity,
              child: Transform.scale(scale: scale, child: child),
            );
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            child: Center(
              child: GestureDetector(
                onTap: onTapPreview,
                child: AspectRatio(
                  aspectRatio: 794 / 1123,
                  child: TemplatePaperHero(
                    templateId: templateId,
                    imageUrl: imageUrl,
                    enabled: isActivePage,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(6),
                        boxShadow: [
                          BoxShadow(
                            color: CleverColors.surfaceInverse.withValues(
                              alpha: 0.12,
                            ),
                            blurRadius: 24,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: imageUrl.isEmpty
                            ? const Center(
                                child: Icon(
                                  Icons.description_outlined,
                                  color: CleverColors.textSecondary,
                                  size: 28,
                                ),
                              )
                            : CachedNetworkImage(
                                imageUrl: imageUrl,
                                fit: BoxFit.cover,
                                placeholder: (context, url) => const Center(
                                  child: SizedBox(
                                    width: 24,
                                    height: 24,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.2,
                                      color: CleverColors.textPrimary,
                                    ),
                                  ),
                                ),
                                errorWidget: (context, url, error) =>
                                    const Center(
                                      child: Icon(
                                        Icons.broken_image_outlined,
                                        color: CleverColors.textSecondary,
                                        size: 28,
                                      ),
                                    ),
                              ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
