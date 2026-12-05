import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_dimensions.dart';

/// Editorial studio A4 preview carousel inside `PreviewStage` with elevated
/// active card and subtly scaled/dimmed adjacent variant ghosts.
class TemplateCarouselPreview extends StatelessWidget {
  final List<String> previewUrls;
  final String thumbnailUrl;
  final bool supportsPhoto;
  final bool usePhoto;
  final PageController pageController;
  final Function(int) onPageChanged;

  const TemplateCarouselPreview({
    super.key,
    required this.previewUrls,
    required this.thumbnailUrl,
    required this.supportsPhoto,
    required this.usePhoto,
    required this.pageController,
    required this.onPageChanged,
  });

  @override
  Widget build(BuildContext context) {
    final itemCount = previewUrls.isEmpty ? 1 : previewUrls.length;
    final fallbackPage =
        supportsPhoto && previewUrls.length > 1 && usePhoto ? 1.0 : 0.0;

    return PageView.builder(
      controller: pageController,
      itemCount: itemCount,
      onPageChanged: onPageChanged,
      clipBehavior: Clip.none,
      itemBuilder: (context, index) {
        final imageUrl = previewUrls.isEmpty ? thumbnailUrl : previewUrls[index];

        return AnimatedBuilder(
          animation: pageController,
          builder: (context, child) {
            final currentPage = pageController.hasClients
                ? (pageController.page ??
                      pageController.initialPage.toDouble())
                : fallbackPage;
            final distance = (currentPage - index).abs().clamp(0.0, 1.0);
            final scale = 1.0 - (0.14 * distance);
            final opacity = 1.0 - (0.45 * distance);

            return Opacity(
              opacity: opacity,
              child: Transform.scale(scale: scale, child: child),
            );
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
            child: Center(
              child: AspectRatio(
                aspectRatio: 794 / 1123,
                child: Container(
                  decoration: BoxDecoration(
                    color: CleverColors.surfaceOnDark,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: CleverColors.borderSubtle,
                      width: CleverStrokes.hairline,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: CleverColors.surfaceInverse.withValues(
                          alpha: 0.10,
                        ),
                        blurRadius: 22,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(15),
                    child: CachedNetworkImage(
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
                      errorWidget: (context, url, error) => const Center(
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
        );
      },
    );
  }
}
