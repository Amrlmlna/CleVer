import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/theme/clever/clever_motion.dart';
import '../../common/widgets/clever/clever_lottery_text.dart';

/// Isolated 1-second countdown text widget with per-digit slot-reel transitions
/// ([CleverLotterySwitcher]) so only changing digits animate while parents
/// never rebuild every second.
class PromoCountdownText extends StatefulWidget {
  final DateTime expiresAt;
  final Duration clockOffset;
  final bool spaced;
  final TextStyle? style;
  final Color? separatorColor;
  final String prefix;
  final VoidCallback? onExpired;

  const PromoCountdownText({
    super.key,
    required this.expiresAt,
    this.clockOffset = Duration.zero,
    this.spaced = true,
    this.style,
    this.separatorColor,
    this.prefix = '',
    this.onExpired,
  });

  static String formatDuration(Duration remaining, {bool spaced = true}) {
    final totalSeconds = remaining.inSeconds.clamp(0, 99 * 3600);
    final hours = (totalSeconds ~/ 3600).toString().padLeft(2, '0');
    final minutes = ((totalSeconds % 3600) ~/ 60).toString().padLeft(2, '0');
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    final sep = spaced ? ' : ' : ':';
    return '$hours$sep$minutes$sep$seconds';
  }

  @override
  State<PromoCountdownText> createState() => _PromoCountdownTextState();
}

class _PromoCountdownTextState extends State<PromoCountdownText> {
  Timer? _timer;
  late Duration _remaining;
  bool _expiredNotified = false;

  @override
  void initState() {
    super.initState();
    _syncRemaining(notifyIfExpired: false);
    if (_remaining > Duration.zero) {
      _startTimer();
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) => _notifyExpired());
    }
  }

  @override
  void didUpdateWidget(covariant PromoCountdownText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.expiresAt != widget.expiresAt ||
        oldWidget.clockOffset != widget.clockOffset) {
      _expiredNotified = false;
      _syncRemaining(notifyIfExpired: false);
      _timer?.cancel();
      if (_remaining > Duration.zero) {
        _startTimer();
      } else {
        WidgetsBinding.instance.addPostFrameCallback((_) => _notifyExpired());
      }
    }
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        _syncRemaining(notifyIfExpired: true);
      });
    });
  }

  void _syncRemaining({required bool notifyIfExpired}) {
    final now = DateTime.now().add(widget.clockOffset);
    final diff = widget.expiresAt.difference(now);
    _remaining = diff.isNegative ? Duration.zero : diff;
    if (_remaining == Duration.zero) {
      _timer?.cancel();
      if (notifyIfExpired) {
        _notifyExpired();
      }
    }
  }

  void _notifyExpired() {
    if (_expiredNotified || !mounted) return;
    _expiredNotified = true;
    widget.onExpired?.call();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mergedStyle = (widget.style ?? const TextStyle()).copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final sepStyle = widget.separatorColor != null
        ? mergedStyle.copyWith(color: widget.separatorColor)
        : mergedStyle;
    final reduceMotion = CleverMotion.reduceMotion(context);
    final travel = ((mergedStyle.fontSize ?? 16) * 0.65).clamp(10.0, 32.0);

    final totalSeconds = _remaining.inSeconds.clamp(0, 99 * 3600);
    final hours = (totalSeconds ~/ 3600).toString().padLeft(2, '0');
    final minutes = ((totalSeconds % 3600) ~/ 60).toString().padLeft(2, '0');
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    final sep = widget.spaced ? ' : ' : ':';
    final fullLabel = '${widget.prefix}$hours$sep$minutes$sep$seconds';

    Widget digitSlot(int index, String digit) {
      return CleverLotterySwitcher(
        duration: const Duration(milliseconds: 340),
        direction: 1,
        alignment: Alignment.center,
        enabled: !reduceMotion,
        travel: travel,
        child: Text(
          digit,
          key: ValueKey('digit_${index}_$digit'),
          style: mergedStyle,
          maxLines: 1,
        ),
      );
    }

    return Semantics(
      label: fullLabel,
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (widget.prefix.isNotEmpty)
            Text(widget.prefix, style: mergedStyle, maxLines: 1),
          digitSlot(0, hours[0]),
          digitSlot(1, hours[1]),
          Text(sep, style: sepStyle, maxLines: 1),
          digitSlot(2, minutes[0]),
          digitSlot(3, minutes[1]),
          Text(sep, style: sepStyle, maxLines: 1),
          digitSlot(4, seconds[0]),
          digitSlot(5, seconds[1]),
        ],
      ),
    );
  }
}
