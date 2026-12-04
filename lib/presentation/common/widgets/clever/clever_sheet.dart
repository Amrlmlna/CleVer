import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../../../core/theme/clever/clever_colors.dart';
import '../../../../core/theme/clever/clever_dimensions.dart';
import '../../../../l10n/generated/app_localizations.dart';

class CleverSheet extends StatelessWidget {
  const CleverSheet({
    super.key,
    required this.child,
    this.showHandle = false,
    this.handleColor = CleverColors.surfaceInverse,
  });

  final Widget child;
  final bool showHandle;
  final Color handleColor;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: CleverColors.bgCanvas,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(CleverRadius.sheet),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (showHandle)
            Padding(
              padding: const EdgeInsets.only(
                top: CleverSpacing.space16,
                bottom: CleverSpacing.space12,
              ),
              child: Center(
                child: Container(
                  width: 47,
                  height: 4,
                  decoration: BoxDecoration(
                    color: handleColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ),
          child,
        ],
      ),
    );
  }
}

/// Standard Clever sheet header: centered drag handle + right-aligned ✕ close
/// button.
class CleverSheetHeader extends StatelessWidget {
  const CleverSheetHeader({
    super.key,
    this.onClose,
    this.handleColor,
  });

  final VoidCallback? onClose;
  final Color? handleColor;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return SizedBox(
      height: 36,
      child: Stack(
        children: [
          Center(
            child: Container(
              width: 47,
              height: 4,
              decoration: BoxDecoration(
                color: handleColor ??
                    CleverColors.surfaceInverse.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Positioned(
            top: 0,
            right: 0,
            child: Semantics(
              button: true,
              label: l10n.close,
              child: GestureDetector(
                onTap: onClose ?? () => Navigator.of(context).pop(),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: const BoxDecoration(
                    color: CleverColors.surfaceSelected,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.close_rounded,
                    size: 18,
                    color: CleverColors.textPrimary,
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

/// Scrollable region with subtle top/bottom edge fades that only appear
/// while there is off-screen content in that direction.
class FadingScrollArea extends StatefulWidget {
  const FadingScrollArea({super.key, required this.child});

  final Widget child;

  @override
  State<FadingScrollArea> createState() => _FadingScrollAreaState();
}

class _FadingScrollAreaState extends State<FadingScrollArea> {
  bool _showTop = false;
  bool _showBottom = false;

  void _updateFromMetrics(ScrollMetrics metrics) {
    final showTop = metrics.pixels > 2.0;
    final showBottom = (metrics.maxScrollExtent - metrics.pixels) > 2.0;
    if (showTop == _showTop && showBottom == _showBottom) return;

    void apply() {
      if (!mounted) return;
      setState(() {
        _showTop = showTop;
        _showBottom = showBottom;
      });
    }

    if (WidgetsBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      WidgetsBinding.instance.addPostFrameCallback((_) => apply());
    } else {
      apply();
    }
  }

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollMetricsNotification>(
      onNotification: (notification) {
        _updateFromMetrics(notification.metrics);
        return false;
      },
      child: NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          _updateFromMetrics(notification.metrics);
          return false;
        },
        child: ShaderMask(
          blendMode: BlendMode.dstIn,
          shaderCallback: (bounds) {
            if (bounds.height <= 0 || (!_showTop && !_showBottom)) {
              return const LinearGradient(
                colors: [Colors.black, Colors.black],
              ).createShader(bounds);
            }
            final topStop = (16.0 / bounds.height).clamp(0.0, 0.35);
            final bottomStop = (1.0 - 28.0 / bounds.height).clamp(0.65, 1.0);
            return LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                _showTop ? Colors.transparent : Colors.black,
                Colors.black,
                Colors.black,
                _showBottom ? Colors.transparent : Colors.black,
              ],
              stops: [0.0, topStop, bottomStop, 1.0],
            ).createShader(bounds);
          },
          child: SingleChildScrollView(
            child: widget.child,
          ),
        ),
      ),
    );
  }
}
