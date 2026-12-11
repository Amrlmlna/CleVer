import 'package:flutter/material.dart';

import '../../../../core/theme/clever/clever_colors.dart';

/// Wraps a vertical scrollable with a scroll-reactive top fade and a bottom
/// gradient feather that protects content passing behind the floating navbar.
class CleverScrollFade extends StatefulWidget {
  const CleverScrollFade({
    super.key,
    required this.child,
    this.backgroundColor = CleverColors.bgCanvas,
    this.topFadeHeight = 16,
    this.showBottomFade = true,
    this.scrollAwareBottomFadeHeight,
  });

  final Widget child;
  final Color backgroundColor;
  final double topFadeHeight;
  final bool showBottomFade;
  final double? scrollAwareBottomFadeHeight;

  /// Bottom scroll clearance for pages hosted inside the main shell so the
  /// final row and pagination controls clear both the floating navbar and the
  /// protective bottom fade.
  static double bottomNavClearance(BuildContext context) =>
      MediaQuery.paddingOf(context).bottom + 112;

  /// Height of the bottom fade overlay covering the floating navbar zone plus
  /// a soft feather above the capsule.
  static double bottomFadeHeight(BuildContext context) =>
      MediaQuery.paddingOf(context).bottom + 94;

  @override
  State<CleverScrollFade> createState() => _CleverScrollFadeState();
}

class _CleverScrollFadeState extends State<CleverScrollFade> {
  double _topFadeOpacity = 0.0;
  double _bottomFadeOpacity = 0.0;

  bool _handleScroll(Notification notification) {
    final metrics = switch (notification) {
      ScrollNotification(depth: 0, :final metrics) => metrics,
      ScrollMetricsNotification(depth: 0, :final metrics) => metrics,
      _ => null,
    };
    if (metrics?.axis != Axis.vertical) return false;
    final top = (metrics!.extentBefore / 16).clamp(0.0, 1.0);
    final bottom = (metrics.extentAfter / 40).clamp(0.0, 1.0);
    if (_topFadeOpacity != top || _bottomFadeOpacity != bottom) {
      setState(() {
        _topFadeOpacity = top;
        _bottomFadeOpacity = bottom;
      });
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final bg = widget.backgroundColor;

    final bottomOpacity = widget.scrollAwareBottomFadeHeight == null
        ? 1.0
        : _bottomFadeOpacity;
    return NotificationListener<Notification>(
      onNotification: _handleScroll,
      child: Stack(
        children: [
          widget.child,
          if (_topFadeOpacity > 0.0)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: IgnorePointer(
                child: Opacity(
                  opacity: _topFadeOpacity,
                  child: Container(
                    height: widget.topFadeHeight,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [bg, bg.withValues(alpha: 0)],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          if (widget.showBottomFade && bottomOpacity > 0)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: IgnorePointer(
                child: Opacity(
                  key: const ValueKey('scroll-bottom-fade'),
                  opacity: bottomOpacity,
                  child: Container(
                    height:
                        widget.scrollAwareBottomFadeHeight ??
                        CleverScrollFade.bottomFadeHeight(context),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: const [0.0, 0.34, 0.62, 1.0],
                        colors: [
                          bg.withValues(alpha: 0),
                          bg.withValues(alpha: 0.72),
                          bg.withValues(alpha: 0.96),
                          bg,
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
