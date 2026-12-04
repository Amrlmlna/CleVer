import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lottie/lottie.dart';

import '../../../../core/theme/clever/clever_colors.dart';

/// Full-screen launch overlay that hands off cleanly from the native static
/// Frame-0 splash to the animated snapping-fingers Lottie mark, triggers a
/// light haptic beat on the snap, and unmounts once faded out.
class CleverSplashOverlay extends StatefulWidget {
  const CleverSplashOverlay({
    super.key,
    required this.child,
    this.preloadedComposition,
    this.onSplashReady,
    this.onSplashComplete,
    this.enableHaptics = true,
    this.startDelay = const Duration(milliseconds: 100),
    this.fadeOutDuration = const Duration(milliseconds: 240),
    this.fallbackReadyTimeout = const Duration(milliseconds: 450),
    this.maxDisplayTimeout = const Duration(milliseconds: 2400),
  });

  static const String assetPath = 'assets/Lottie/SplashLogoSnap.json';

  /// Matches Android 12+ native splash icon scaling (1024 / 1152 * 240dp).
  static const double logoSize = 214;

  /// Normalized progress (~300ms into 850ms) matching the snap impact beat.
  static const double snapHapticProgress = 0.35;

  final Widget child;
  final LottieComposition? preloadedComposition;
  final VoidCallback? onSplashReady;
  final VoidCallback? onSplashComplete;
  final bool enableHaptics;
  final Duration startDelay;
  final Duration fadeOutDuration;
  final Duration fallbackReadyTimeout;
  final Duration maxDisplayTimeout;

  @override
  State<CleverSplashOverlay> createState() => _CleverSplashOverlayState();
}

class _CleverSplashOverlayState extends State<CleverSplashOverlay>
    with TickerProviderStateMixin {
  late final AnimationController _lottieController;
  late final AnimationController _fadeController;

  LottieComposition? _composition;
  bool _dismissed = false;
  bool _readyNotified = false;
  bool _completeNotified = false;
  bool _hapticTriggered = false;
  bool _fadeStarted = false;
  bool _playbackScheduled = false;

  Timer? _readyTimer;
  Timer? _startTimer;
  Timer? _reducedMotionTimer;
  Timer? _failsafeTimer;

  @override
  void initState() {
    super.initState();
    _lottieController = AnimationController(vsync: this)
      ..addListener(_onLottieTick)
      ..addStatusListener(_onLottieStatus);
    _fadeController = AnimationController(
      vsync: this,
      duration: widget.fadeOutDuration,
    )..addStatusListener(_onFadeStatus);

    _failsafeTimer = Timer(widget.maxDisplayTimeout, () {
      _notifyReady();
      _startFadeOut();
    });

    if (widget.preloadedComposition != null) {
      _composition = widget.preloadedComposition;
      _lottieController.duration = _composition!.duration;
      // Release FlutterNativeSplash.preserve() immediately so Flutter renders Frame 0.
      _notifyReady();
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _schedulePlaybackAfterFirstFrame(),
      );
    } else {
      _readyTimer = Timer(widget.fallbackReadyTimeout, _notifyReady);
    }
  }

  @override
  void dispose() {
    _readyTimer?.cancel();
    _startTimer?.cancel();
    _reducedMotionTimer?.cancel();
    _failsafeTimer?.cancel();
    _lottieController
      ..removeListener(_onLottieTick)
      ..removeStatusListener(_onLottieStatus)
      ..dispose();
    _fadeController
      ..removeStatusListener(_onFadeStatus)
      ..dispose();
    super.dispose();
  }

  void _notifyReady() {
    if (_readyNotified) return;
    _readyNotified = true;
    widget.onSplashReady?.call();
  }

  void _notifyComplete() {
    if (_completeNotified) return;
    _completeNotified = true;
    widget.onSplashComplete?.call();
  }

  void _onLottieTick() {
    if (_hapticTriggered || !widget.enableHaptics) return;
    if (_lottieController.value >= CleverSplashOverlay.snapHapticProgress) {
      _hapticTriggered = true;
      HapticFeedback.lightImpact();
    }
  }

  void _onLottieStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      _startFadeOut();
    }
  }

  void _onFadeStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && mounted && !_dismissed) {
      setState(() => _dismissed = true);
    }
  }

  void _handleAssetLoaded(LottieComposition composition) {
    if (_composition != null || !mounted) return;
    _composition = composition;
    _lottieController.duration = composition.duration;
    _readyTimer?.cancel();
    _notifyReady();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _schedulePlaybackAfterFirstFrame(),
    );
  }

  void _schedulePlaybackAfterFirstFrame() {
    if (_playbackScheduled || !mounted || _fadeStarted || _composition == null) {
      return;
    }
    _playbackScheduled = true;

    if (MediaQuery.disableAnimationsOf(context)) {
      _lottieController.value = 1.0;
      _reducedMotionTimer = Timer(
        const Duration(milliseconds: 250),
        _startFadeOut,
      );
      return;
    }

    if (widget.startDelay <= Duration.zero) {
      _lottieController.forward(from: 0);
      return;
    }

    _startTimer = Timer(widget.startDelay, () {
      if (mounted && !_fadeStarted) {
        _lottieController.forward(from: 0);
      }
    });
  }

  void _startFadeOut() {
    if (_fadeStarted || !mounted) return;
    _failsafeTimer?.cancel();
    _startTimer?.cancel();
    _reducedMotionTimer?.cancel();
    _notifyComplete();
    setState(() => _fadeStarted = true);
    _fadeController.forward();
  }

  @override
  Widget build(BuildContext context) {
    if (_dismissed) {
      return widget.child;
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        IgnorePointer(
          ignoring: _fadeStarted,
          child: FadeTransition(
            opacity: ReverseAnimation(
              CurvedAnimation(parent: _fadeController, curve: Curves.easeOut),
            ),
            child: ColoredBox(
              color: CleverColors.bgCanvas,
              child: Center(
                child: _composition != null
                    ? Lottie(
                        composition: _composition,
                        controller: _lottieController,
                        width: CleverSplashOverlay.logoSize,
                        height: CleverSplashOverlay.logoSize,
                        fit: BoxFit.contain,
                      )
                    : Lottie.asset(
                        CleverSplashOverlay.assetPath,
                        width: CleverSplashOverlay.logoSize,
                        height: CleverSplashOverlay.logoSize,
                        controller: _lottieController,
                        repeat: false,
                        fit: BoxFit.contain,
                        onLoaded: _handleAssetLoaded,
                        errorBuilder: (_, _, _) {
                          _notifyReady();
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            _startFadeOut();
                          });
                          return const SizedBox.shrink();
                        },
                      ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
