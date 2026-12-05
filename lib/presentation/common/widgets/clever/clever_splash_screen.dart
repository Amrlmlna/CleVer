import 'dart:async';

import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

import '../../../../core/theme/clever/clever_colors.dart';

/// Dedicated launch splash layer that plays the snapping-fingers Lottie mark
/// unobstructed, then fades out cleanly once [fadeOut] is triggered.
class CleverSplashScreen extends StatefulWidget {
  const CleverSplashScreen({
    super.key,
    required this.onAnimationComplete,
    this.fadeOut = false,
    this.onDismissed,
    this.startDelay = const Duration(milliseconds: 50),
    this.fadeOutDuration = const Duration(milliseconds: 200),
  });

  static const String assetPath = 'assets/Lottie/SplashLogoSnap.json';
  static const String fallbackLogoAsset = 'assets/icon/logo_splash.png';

  /// Matches Android 12+ native splash icon scaling (1024 / 1152 * 240dp).
  static const double logoSize = 214;

  final VoidCallback onAnimationComplete;
  final bool fadeOut;
  final VoidCallback? onDismissed;
  final Duration startDelay;
  final Duration fadeOutDuration;

  @override
  State<CleverSplashScreen> createState() => _CleverSplashScreenState();
}

class _CleverSplashScreenState extends State<CleverSplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this);
  Timer? _timer;
  bool _completed = false;

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _finish() {
    if (_completed || !mounted) return;
    _completed = true;
    widget.onAnimationComplete();
  }

  Widget _staticFallback() {
    return Image.asset(
      CleverSplashScreen.fallbackLogoAsset,
      width: CleverSplashScreen.logoSize,
      height: CleverSplashScreen.logoSize,
      fit: BoxFit.contain,
    );
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: widget.fadeOut,
      child: AnimatedOpacity(
        opacity: widget.fadeOut ? 0 : 1,
        duration: widget.fadeOutDuration,
        curve: Curves.easeOut,
        onEnd: () {
          if (widget.fadeOut) {
            widget.onDismissed?.call();
          }
        },
        child: ColoredBox(
          color: CleverColors.bgCanvas,
          child: Center(
            child: Lottie.asset(
              CleverSplashScreen.assetPath,
              controller: _controller,
              width: CleverSplashScreen.logoSize,
              height: CleverSplashScreen.logoSize,
              fit: BoxFit.contain,
              repeat: false,
              frameBuilder: (context, child, composition) =>
                  composition != null ? child : _staticFallback(),
              onLoaded: (composition) {
                if (!mounted) return;
                _controller.duration = composition.duration;
                _timer?.cancel();
                if (widget.startDelay <= Duration.zero) {
                  _controller.forward(from: 0).whenComplete(_finish);
                  return;
                }
                _timer = Timer(widget.startDelay, () {
                  if (!mounted) return;
                  _controller.forward(from: 0).whenComplete(_finish);
                });
              },
              errorBuilder: (_, _, _) {
                WidgetsBinding.instance.addPostFrameCallback((_) => _finish());
                return _staticFallback();
              },
            ),
          ),
        ),
      ),
    );
  }
}
