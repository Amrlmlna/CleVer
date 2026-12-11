import 'dart:async';
import 'package:flutter/material.dart';

import '../../../core/services/feedback_service.dart';
import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_dimensions.dart';

/// Tactile Plum slide-to-confirm bar styled after the Clever 2.0 Template
/// Preview bottom action bar.
class SwipeToConfirmButton extends StatefulWidget {
  final Widget child;
  final FutureOr<void> Function()? onConfirm;
  final bool isLoading;

  const SwipeToConfirmButton({
    super.key,
    required this.child,
    required this.onConfirm,
    this.isLoading = false,
  });

  @override
  State<SwipeToConfirmButton> createState() => _SwipeToConfirmButtonState();
}

class _SwipeToConfirmButtonState extends State<SwipeToConfirmButton>
    with SingleTickerProviderStateMixin {
  double _dragPosition = 0.0;
  bool _isConfirmed = false;
  bool _isDragging = false;
  late final AnimationController _chevronController;

  static const double _trackHeight = 64.0;
  static const double _thumbInset = 4.0;
  static const double _thumbWidth = 84.0;
  static const double _thumbHeight = _trackHeight - (_thumbInset * 2);

  @override
  void initState() {
    super.initState();
    _chevronController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
    if (!widget.isLoading) {
      _chevronController.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(SwipeToConfirmButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isLoading && !oldWidget.isLoading) {
      _chevronController.stop();
    } else if (!widget.isLoading && oldWidget.isLoading) {
      setState(() {
        _isConfirmed = false;
        _dragPosition = 0.0;
      });
      _chevronController.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _chevronController.dispose();
    super.dispose();
  }

  void _resetIfIdle() {
    if (!mounted || widget.isLoading || !_isConfirmed) return;
    setState(() {
      _isConfirmed = false;
      _dragPosition = 0.0;
    });
    _chevronController.repeat(reverse: true);
  }

  @override
  Widget build(BuildContext context) {
    final bool isDisabled = widget.onConfirm == null || widget.isLoading;
    final bool showThumb = !widget.isLoading && !_isConfirmed;

    return LayoutBuilder(
      builder: (context, constraints) {
        final double maxWidth = constraints.maxWidth;
        final double maxDrag =
            (maxWidth - _thumbWidth - (_thumbInset * 2)).clamp(
          0.0,
          double.infinity,
        );
        final double trailWidth = showThumb
            ? (_dragPosition + _thumbWidth + _thumbInset).clamp(0.0, maxWidth)
            : maxWidth;

        return Opacity(
          opacity: isDisabled ? 0.6 : 1.0,
          child: Container(
            height: _trackHeight,
            clipBehavior: Clip.hardEdge,
            decoration: BoxDecoration(
              color: CleverColors.surfaceSelected,
              borderRadius: BorderRadius.circular(32),
              border: Border.all(
                color: CleverColors.borderSubtle,
                width: CleverStrokes.hairline,
              ),
            ),
            child: Stack(
              children: [
                if (_dragPosition > 0 || !showThumb)
                  AnimatedContainer(
                    duration: _isDragging
                        ? Duration.zero
                        : const Duration(milliseconds: 260),
                    curve: Curves.easeOutCubic,
                    width: trailWidth,
                    height: _trackHeight,
                    decoration: BoxDecoration(
                      color: CleverColors.bgAi.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(32),
                    ),
                  ),

                Align(
                  alignment: Alignment.center,
                  child: Padding(
                    padding: EdgeInsets.only(
                      left: showThumb ? 92 : 16,
                      right: 16,
                    ),
                    child: widget.child,
                  ),
                ),

                if (showThumb)
                  AnimatedPositioned(
                    duration: _isDragging
                        ? Duration.zero
                        : const Duration(milliseconds: 280),
                    curve: Curves.easeOutBack,
                    left: _thumbInset + _dragPosition,
                    top: _thumbInset,
                    child: GestureDetector(
                      onHorizontalDragStart: isDisabled
                          ? null
                          : (_) => setState(() => _isDragging = true),
                      onHorizontalDragUpdate: isDisabled
                          ? null
                          : (details) {
                              setState(() {
                                _dragPosition = (_dragPosition + details.delta.dx)
                                    .clamp(0.0, maxDrag);
                              });
                            },
                      onHorizontalDragCancel: isDisabled
                          ? null
                          : () => setState(() {
                              _isDragging = false;
                              _dragPosition = 0.0;
                            }),
                      onHorizontalDragEnd: isDisabled
                          ? null
                          : (_) {
                              setState(() => _isDragging = false);
                              if (maxDrag > 0 &&
                                  _dragPosition >= maxDrag * 0.78) {
                                CleverFeedback.celebrate();
                                _chevronController.stop();
                                setState(() {
                                  _dragPosition = maxDrag;
                                  _isConfirmed = true;
                                });
                                final result = widget.onConfirm?.call();
                                if (result is Future) {
                                  result.whenComplete(_resetIfIdle);
                                } else {
                                  WidgetsBinding.instance.addPostFrameCallback(
                                    (_) => _resetIfIdle(),
                                  );
                                }
                              } else {
                                setState(() => _dragPosition = 0.0);
                              }
                            },
                      child: Container(
                        width: _thumbWidth,
                        height: _thumbHeight,
                        decoration: BoxDecoration(
                          color: CleverColors.bgAi,
                          borderRadius: BorderRadius.circular(28),
                          boxShadow: [
                            BoxShadow(
                              color: CleverColors.bgAi.withValues(alpha: 0.22),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Center(
                          child: AnimatedBuilder(
                            animation: _chevronController,
                            builder: (context, child) {
                              final t = Curves.easeInOut.transform(
                                _chevronController.value,
                              );
                              return Transform.translate(
                                offset: Offset(-2.0 + (5.0 * t), 0),
                                child: Opacity(
                                  opacity: 0.55 + (0.45 * t),
                                  child: child,
                                ),
                              );
                            },
                            child: const Icon(
                              Icons.keyboard_double_arrow_right_rounded,
                              color: CleverColors.textOnDark,
                              size: 24,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
