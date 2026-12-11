import 'package:flutter/material.dart';
import 'package:flutter_micro_interactions/flutter_micro_interactions.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_dimensions.dart';
import '../../../core/theme/clever/clever_typography.dart';

/// Shared page header band (Figma 729:1034 / 738:1227, Profile Settings source
/// of truth): sheet with brush doodles, back arrow, auto-fitting title, and
/// optional trailing action.
class CleverPageHeader extends StatelessWidget {
  final String title;
  final TextStyle? titleStyle;

  /// Close callback — Profile Settings passes the OpenContainer collapse;
  /// plain pushed pages may omit it to use the navigator/router.
  final VoidCallback? onClose;

  /// Whether to render the back arrow. Defaults to true when [onClose] is
  /// given; tab pages pass false.
  final bool? showBack;

  /// Optional right-side action (e.g. the notification bell on tab pages).
  final Widget? trailing;

  /// Optional override for the header background color (defaults to
  /// [CleverColors.surfaceInverse]).
  final Color? backgroundColor;

  /// Optional override for the header foreground color (defaults to
  /// [CleverColors.textOnInverse]).
  final Color? foregroundColor;

  const CleverPageHeader({
    super.key,
    required this.title,
    this.titleStyle,
    this.onClose,
    this.showBack,
    this.trailing,
    this.backgroundColor,
    this.foregroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final showBackArrow = showBack ?? onClose != null;
    final bgColor = backgroundColor ?? CleverColors.surfaceInverse;
    final fgColor = foregroundColor ?? CleverColors.textOnInverse;
    final hasCustomBg = backgroundColor != null;

    return RepaintBoundary(
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(
          bottom: Radius.circular(CleverRadius.sheet),
        ),
        child: Container(
        height: 170,
        color: bgColor,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Positioned(
              right: -37,
              bottom: -181,
              child: Image.asset(
                'assets/images/home/header_doodle_blob.png',
                width: 172,
                cacheWidth: 516,
                opacity: AlwaysStoppedAnimation<double>(
                  hasCustomBg ? 0.12 : 0.35,
                ),
                color: hasCustomBg ? fgColor : null,
                colorBlendMode: hasCustomBg ? BlendMode.srcIn : null,
              ),
            ),
            Positioned(
              left: -17,
              top: 35,
              child: Image.asset(
                'assets/images/home/header_doodle_sketch.png',
                width: 224,
                cacheWidth: 672,
                opacity: AlwaysStoppedAnimation<double>(
                  hasCustomBg ? 0.12 : 0.27,
                ),
                color: hasCustomBg ? fgColor : null,
                colorBlendMode: hasCustomBg ? BlendMode.srcIn : null,
              ),
            ),
            SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.only(left: 22, right: 22, bottom: 23),
                child: Align(
                  alignment: Alignment.bottomLeft,
                  child: Row(
                    children: [
                      if (showBackArrow) ...[
                        TapFeedback.scale(
                          child: GestureDetector(
                            onTap: onClose ?? () => _defaultBack(context),
                            behavior: HitTestBehavior.opaque,
                            child: SizedBox(
                              width: 40,
                              height: 40,
                              child: Icon(
                                Icons.arrow_back_rounded,
                                color: fgColor,
                                size: 28,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                      ],
                      Expanded(
                        child: _AutoFitHeaderTitle(
                          title: title,
                          style: (titleStyle ?? CleverTypography.pageHeader)
                              .copyWith(color: fgColor),
                        ),
                      ),
                      if (trailing != null) ...[
                        const SizedBox(width: 12),
                        trailing!,
                      ],
                    ],
                  ),
                ),
              ),
            ),
            ],
          ),
        ),
      ),
    );
  }

  void _defaultBack(BuildContext context) {
    final navigator = Navigator.maybeOf(context);
    if (navigator != null && navigator.canPop()) {
      navigator.pop();
      return;
    }
    final router = GoRouter.maybeOf(context);
    if (router != null) {
      if (router.canPop()) {
        router.pop();
      } else {
        router.go('/');
      }
    }
  }
}

class _AutoFitHeaderTitle extends StatelessWidget {
  const _AutoFitHeaderTitle({
    required this.title,
    required this.style,
  });

  final String title;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final maxSize = style.fontSize ?? 26.0;
    final minSize = maxSize.clamp(0.0, 18.0);
    final textDirection = Directionality.of(context);
    final textScaler = MediaQuery.textScalerOf(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth;
        var chosenSize = maxSize;

        double measureWidth(double size) {
          final candidate = style.copyWith(
            fontSize: size,
            letterSpacing: size * -0.02,
          );
          final painter = TextPainter(
            text: TextSpan(text: title, style: candidate),
            maxLines: 1,
            textDirection: textDirection,
            textScaler: textScaler,
          )..layout();
          final w = painter.width;
          painter.dispose();
          return w;
        }

        if (maxWidth.isFinite && maxWidth > 0) {
          final maxMeasured = measureWidth(maxSize);
          if (maxMeasured > maxWidth) {
            chosenSize = (maxSize * (maxWidth / maxMeasured))
                .floorToDouble()
                .clamp(minSize, maxSize);
            while (chosenSize > minSize && measureWidth(chosenSize) > maxWidth) {
              chosenSize -= 1.0;
            }
          }
        }

        final resolvedStyle = style.copyWith(
          fontSize: chosenSize,
          letterSpacing: chosenSize * -0.02,
        );

        return Text(
          title,
          style: resolvedStyle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        );
      },
    );
  }
}
