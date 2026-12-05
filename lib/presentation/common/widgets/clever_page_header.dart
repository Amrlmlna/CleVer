import 'package:flutter/material.dart';
import 'package:flutter_micro_interactions/flutter_micro_interactions.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_dimensions.dart';
import '../../../core/theme/clever/clever_typography.dart';

/// Shared page header band (Figma 729:1034 / 738:1227): midnight sheet with
/// the brush doodles, back arrow, and h1 title. Used by Profile Settings,
/// the Notifications page, and the tab pages' own headers.
class CleverPageHeader extends StatelessWidget {
  final String title;

  /// Close callback — Profile Settings passes the OpenContainer collapse;
  /// plain pushed pages may omit it to use the router.
  final VoidCallback? onClose;

  /// Whether to render the back arrow. Defaults to true when [onClose] is
  /// given; tab pages pass false.
  final bool? showBack;

  /// Optional right-side action (e.g. the notification bell on tab pages).
  final Widget? trailing;

  /// Optional override for the header title style (default: [CleverTypography.h1]).
  final TextStyle? titleStyle;

  const CleverPageHeader({
    super.key,
    required this.title,
    this.onClose,
    this.showBack,
    this.trailing,
    this.titleStyle,
  });

  @override
  Widget build(BuildContext context) {
    final showBackArrow = showBack ?? onClose != null;

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(
        bottom: Radius.circular(CleverRadius.sheet),
      ),
      child: Container(
        height: 170,
        color: CleverColors.surfaceInverse,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Positioned(
              right: -37,
              bottom: -181,
              child: Opacity(
                opacity: 0.35,
                child: Image.asset(
                  'assets/images/home/header_doodle_blob.png',
                  width: 172,
                ),
              ),
            ),
            Positioned(
              left: -17,
              top: 35,
              child: Opacity(
                opacity: 0.27,
                child: Image.asset(
                  'assets/images/home/header_doodle_sketch.png',
                  width: 224,
                ),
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
                            child: const SizedBox(
                              width: 40,
                              height: 40,
                              child: Icon(
                                Icons.arrow_back_rounded,
                                color: CleverColors.textOnInverse,
                                size: 28,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 24),
                      ],
                      Expanded(
                        child: Text(
                          title,
                          style:
                              titleStyle ??
                              CleverTypography.h1.copyWith(
                                color: CleverColors.textOnInverse,
                              ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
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
    );
  }

  void _defaultBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/');
    }
  }
}
