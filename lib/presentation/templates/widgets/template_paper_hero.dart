import 'dart:ui' show lerpDouble;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_motion.dart';

/// Shared-element A4 paper morph from Catalog → Preview, mirroring
/// [DraftFolderHero]'s arc tween and smooth shadow/radius lift.
class TemplatePaperHero extends StatelessWidget {
  const TemplatePaperHero({
    super.key,
    required this.templateId,
    required this.imageUrl,
    required this.child,
    this.enabled = true,
    this.beginRadius = 4.0,
    this.endRadius = 6.0,
  });

  final String templateId;
  final String imageUrl;
  final Widget child;
  final bool enabled;
  final double beginRadius;
  final double endRadius;

  @override
  Widget build(BuildContext context) {
    if (!enabled || CleverMotion.reduceMotion(context)) return child;
    return Hero(
      tag: (TemplatePaperHero, templateId),
      createRectTween: (begin, end) =>
          MaterialRectArcTween(begin: begin, end: end),
      flightShuttleBuilder: (context, animation, direction, from, to) {
        return AnimatedBuilder(
          animation: animation,
          builder: (context, _) {
            final t = animation.value.clamp(0.0, 1.0);
            final radius = lerpDouble(beginRadius, endRadius, t)!;
            return DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(radius),
                boxShadow: [
                  BoxShadow(
                    color: CleverColors.surfaceInverse.withValues(
                      alpha: lerpDouble(0.10, 0.14, t)!,
                    ),
                    blurRadius: lerpDouble(12, 24, t)!,
                    offset: Offset(0, lerpDouble(4, 8, t)!),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(radius),
                child: imageUrl.isEmpty
                    ? const SizedBox.expand(
                        child: ColoredBox(color: Colors.white),
                      )
                    : CachedNetworkImage(
                        imageUrl: imageUrl,
                        fit: BoxFit.cover,
                        errorWidget: (_, _, _) => const ColoredBox(
                          color: Colors.white,
                          child: Center(
                            child: Icon(
                              Icons.description_outlined,
                              color: CleverColors.textSecondary,
                              size: 24,
                            ),
                          ),
                        ),
                      ),
              ),
            );
          },
        );
      },
      child: child,
    );
  }
}
