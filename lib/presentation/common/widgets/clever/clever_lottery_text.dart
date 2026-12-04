import 'dart:async';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Smooth vertical lottery/slot-reel text rotator with directional motion blur
/// and decelerating iOS-style easing. Drives either a timer loop over [messages]
/// or real backend stage updates pushed via [liveMessage].
class CleverLotteryText extends StatefulWidget {
  const CleverLotteryText({
    super.key,
    this.messages = const [],
    this.liveMessage,
    required this.style,
    this.displayDuration = const Duration(milliseconds: 1900),
    this.minHoldDuration = const Duration(milliseconds: 700),
    this.spinDuration = const Duration(milliseconds: 560),
    this.enabled = true,
    this.slotHeight = 34,
  });

  final List<String> messages;
  final ValueListenable<String>? liveMessage;
  final TextStyle style;
  final Duration displayDuration;
  final Duration minHoldDuration;
  final Duration spinDuration;
  final bool enabled;
  final double slotHeight;

  @override
  State<CleverLotteryText> createState() => _CleverLotteryTextState();
}

class _CleverLotteryTextState extends State<CleverLotteryText>
    with SingleTickerProviderStateMixin {
  static const _spinCurve = Cubic(0.22, 1.0, 0.36, 1.0);

  late final AnimationController _controller;
  late final CurvedAnimation _curvedAnimation;
  Timer? _holdTimer;

  int _currentIndex = 0;
  int _nextIndex = 0;
  String _currentText = '';
  String _nextText = '';
  String? _queuedLiveText;
  bool _holdActive = false;
  bool _isSpinning = false;

  bool get _isLiveMode => widget.liveMessage != null;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.spinDuration,
    );
    _curvedAnimation = CurvedAnimation(
      parent: _controller,
      curve: _spinCurve,
    );
    _controller.addStatusListener(_handleAnimationStatus);
    _syncSource(attachListener: true);
  }

  @override
  void didUpdateWidget(covariant CleverLotteryText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.spinDuration != widget.spinDuration) {
      _controller.duration = widget.spinDuration;
    }
    final liveChanged = oldWidget.liveMessage != widget.liveMessage;
    final messagesChanged = !listEquals(oldWidget.messages, widget.messages);
    if (liveChanged || messagesChanged || oldWidget.enabled != widget.enabled) {
      if (liveChanged) {
        oldWidget.liveMessage?.removeListener(_onLiveChanged);
      }
      _holdTimer?.cancel();
      _controller.stop();
      _isSpinning = false;
      _holdActive = false;
      _queuedLiveText = null;
      _syncSource(attachListener: liveChanged);
    }
  }

  @override
  void dispose() {
    widget.liveMessage?.removeListener(_onLiveChanged);
    _holdTimer?.cancel();
    _curvedAnimation.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _syncSource({required bool attachListener}) {
    if (_isLiveMode) {
      if (attachListener) {
        widget.liveMessage!.addListener(_onLiveChanged);
      }
      _currentText = widget.liveMessage!.value;
      _nextText = _currentText;
      _startLiveHoldTimer();
    } else {
      if (_currentIndex >= widget.messages.length) {
        _currentIndex = 0;
      }
      _nextIndex = _currentIndex;
      _currentText = widget.messages.isNotEmpty
          ? widget.messages[_currentIndex]
          : '';
      _nextText = _currentText;
      _startSchedule();
    }
  }

  void _startSchedule() {
    _holdTimer?.cancel();
    if (_isLiveMode || !widget.enabled || widget.messages.length <= 1) return;
    _holdTimer = Timer(widget.displayDuration, _beginTimerSpin);
  }

  void _beginTimerSpin() {
    if (!mounted || _isSpinning || widget.messages.length <= 1) return;
    _nextIndex = (_currentIndex + 1) % widget.messages.length;
    _startSpinTo(widget.messages[_nextIndex]);
  }

  void _startLiveHoldTimer() {
    _holdTimer?.cancel();
    if (!_isLiveMode || !widget.enabled) {
      _holdActive = false;
      return;
    }
    _holdActive = true;
    _holdTimer = Timer(widget.minHoldDuration, () {
      _holdActive = false;
      _flushQueuedLive();
    });
  }

  void _onLiveChanged() {
    if (!mounted || !_isLiveMode) return;
    final incoming = widget.liveMessage!.value;
    if (incoming.isEmpty) return;

    if (!widget.enabled) {
      setState(() {
        _currentText = incoming;
        _nextText = incoming;
      });
      return;
    }

    if (_isSpinning) {
      // ponytail: latest-wins queue drops bursty sub-700ms intermediate stages.
      _queuedLiveText = incoming == _nextText ? null : incoming;
      return;
    }

    if (incoming == _currentText) {
      _queuedLiveText = null;
      return;
    }

    if (!_holdActive) {
      _startSpinTo(incoming);
    } else {
      _queuedLiveText = incoming;
    }
  }

  void _flushQueuedLive() {
    if (!mounted || _isSpinning) return;
    final next = _queuedLiveText;
    _queuedLiveText = null;
    if (next == null || next == _currentText) return;
    _startSpinTo(next);
  }

  void _startSpinTo(String next) {
    _holdTimer?.cancel();
    _holdActive = false;
    setState(() {
      _nextText = next;
      _isSpinning = true;
    });
    _controller.forward(from: 0);
  }

  void _handleAnimationStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed || !mounted) return;
    setState(() {
      _currentIndex = _nextIndex;
      _currentText = _nextText;
      _isSpinning = false;
    });

    if (_isLiveMode) {
      _startLiveHoldTimer();
    } else {
      _startSchedule();
    }
  }

  Widget _buildSingleLineText(String text) {
    return Center(
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        softWrap: false,
        textAlign: TextAlign.center,
        style: widget.style,
      ),
    );
  }

  Widget _buildReelLayer({
    required String text,
    required double dy,
    required double opacity,
    required double scale,
    required double sigmaY,
    required double sigmaX,
  }) {
    final base = _buildSingleLineText(text);
    final blurred = sigmaY > 0.05
        ? ImageFiltered(
            imageFilter: ImageFilter.blur(
              sigmaX: sigmaX,
              sigmaY: sigmaY,
              tileMode: TileMode.decal,
            ),
            child: base,
          )
        : base;

    return Transform.translate(
      offset: Offset(0, dy),
      child: Transform.scale(
        scale: scale,
        child: Opacity(opacity: opacity, child: blurred),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_currentText.isEmpty && !_isSpinning) {
      return SizedBox(height: widget.slotHeight, width: double.infinity);
    }

    final activeLabel = _isSpinning ? _nextText : _currentText;

    final Widget reelChild;
    if (!widget.enabled || !_isSpinning) {
      reelChild = _buildSingleLineText(_currentText);
    } else {
      reelChild = ShaderMask(
        shaderCallback: (bounds) => const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.transparent,
            Colors.white,
            Colors.white,
            Colors.transparent,
          ],
          stops: [0.0, 0.18, 0.82, 1.0],
        ).createShader(bounds),
        blendMode: BlendMode.dstIn,
        child: AnimatedBuilder(
          animation: _curvedAnimation,
          builder: (context, _) {
            final t = _curvedAnimation.value.clamp(0.0, 1.0);
            final travel = widget.slotHeight * 0.85;

            final outBlurFactor = (t * 1.6).clamp(0.0, 1.0);
            final inBlurFactor = ((1.0 - t) * 1.4).clamp(0.0, 1.0);

            return Stack(
              fit: StackFit.expand,
              children: [
                _buildReelLayer(
                  text: _currentText,
                  dy: -t * travel,
                  opacity: (1.0 - t * 1.45).clamp(0.0, 1.0),
                  scale: 1.0 - 0.04 * t,
                  sigmaY: 5.0 * outBlurFactor,
                  sigmaX: 0.6 * outBlurFactor,
                ),
                _buildReelLayer(
                  text: _nextText,
                  dy: (1.0 - t) * travel,
                  opacity: ((t - 0.15) / 0.75).clamp(0.0, 1.0),
                  scale: 0.96 + 0.04 * t,
                  sigmaY: 5.0 * inBlurFactor,
                  sigmaX: 0.6 * inBlurFactor,
                ),
              ],
            );
          },
        ),
      );
    }

    return Semantics(
      container: true,
      liveRegion: true,
      label: activeLabel,
      child: ExcludeSemantics(
        child: SizedBox(
          height: widget.slotHeight,
          width: double.infinity,
          child: ClipRect(child: reelChild),
        ),
      ),
    );
  }
}
