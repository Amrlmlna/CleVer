import 'package:flutter/material.dart';
import 'package:flutter_micro_interactions/flutter_micro_interactions.dart';

import '../../../../core/services/feedback_service.dart';
import '../../../../core/theme/clever/clever_colors.dart';
import '../../../../core/theme/clever/clever_dimensions.dart';
import '../../../../core/theme/clever/clever_motion.dart';
import '../../../../core/theme/clever/clever_typography.dart';

enum CleverButtonStyle { inverse, canvas, danger }

class CleverButton extends StatefulWidget {
  const CleverButton({
    super.key,
    required this.label,
    this.onTap,
    this.style = CleverButtonStyle.inverse,
    this.height = CleverSizes.actionBar,
    this.labelStyle,
    this.horizontalPadding = CleverSpacing.space24,
    this.busy = false,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onTap;
  final CleverButtonStyle style;
  final double height;
  final TextStyle? labelStyle;
  final double horizontalPadding;

  /// While true the label swaps for a spinner (via ButtonStates) and taps
  /// are disabled — for save/submit actions. Backwards compatible: every
  /// existing call site stays idle by default.
  final bool busy;

  /// When true (default), stretches to fill parent width. Pass false for
  /// centered/intrinsic-width pill CTAs.
  final bool expand;

  @override
  State<CleverButton> createState() => _CleverButtonState();
}

class _CleverButtonState extends State<CleverButton> {
  late final ButtonStateController _states = ButtonStateController(
    widget.busy ? MicroButtonState.loading : MicroButtonState.idle,
  );
  bool _pressed = false;

  @override
  void didUpdateWidget(CleverButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.busy != oldWidget.busy) {
      widget.busy ? _states.setLoading() : _states.setIdle();
    }
    if ((widget.busy || widget.onTap == null) && _pressed) {
      _pressed = false;
    }
  }

  @override
  void dispose() {
    _states.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final (fill, foreground) = switch (widget.style) {
      CleverButtonStyle.inverse => (
        CleverColors.surfaceInverse,
        CleverColors.textOnDark,
      ),
      CleverButtonStyle.canvas => (
        CleverColors.bgCanvas,
        CleverColors.textPrimary,
      ),
      CleverButtonStyle.danger => (
        CleverColors.bgDanger,
        CleverColors.textOnDark,
      ),
    };
    final overlay = (widget.style == CleverButtonStyle.inverse ||
            widget.style == CleverButtonStyle.danger)
        ? CleverColors.textOnDark.withValues(alpha: 0.15)
        : CleverColors.surfaceInverse.withValues(alpha: 0.12);

    final isInteractive = !widget.busy && widget.onTap != null;
    final reduceMotion = CleverMotion.reduceMotion(context);

    final content = ButtonStates(
      controller: _states,
      duration: const Duration(milliseconds: 200),
      loadingBuilder: (_) => Container(
        height: widget.height,
        padding: EdgeInsets.symmetric(horizontal: widget.horizontalPadding),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(CleverRadius.button),
        ),
        child: SizedBox.square(
          dimension: widget.height * 0.44,
          child: CircularProgressIndicator(
            strokeWidth: 2.5,
            strokeCap: StrokeCap.round,
            color: foreground,
          ),
        ),
      ),
      child: ElevatedButton(
        onPressed: isInteractive
            ? () {
                CleverFeedback.tap();
                widget.onTap!();
              }
            : null,
        style: ButtonStyle(
          elevation: const WidgetStatePropertyAll(0),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          minimumSize: WidgetStatePropertyAll(
            widget.expand
                ? Size.fromHeight(widget.height)
                : Size(0, widget.height),
          ),
          padding: WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: widget.horizontalPadding),
          ),
          textStyle: WidgetStatePropertyAll(
            widget.labelStyle ?? CleverTypography.h4,
          ),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(CleverRadius.button),
            ),
          ),
          overlayColor: WidgetStatePropertyAll(overlay),
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.disabled)
                ? CleverColors.stateDisabled
                : fill,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.disabled)
                ? CleverColors.textOnDark
                : foreground,
          ),
        ),
        child: Text(widget.label, textAlign: TextAlign.center),
      ),
    );

    final scaled = Listener(
      onPointerDown: isInteractive ? (_) => setState(() => _pressed = true) : null,
      onPointerUp: isInteractive ? (_) => setState(() => _pressed = false) : null,
      onPointerCancel: isInteractive
          ? (_) => setState(() => _pressed = false)
          : null,
      child: AnimatedScale(
        scale: (!reduceMotion && _pressed && isInteractive) ? 0.97 : 1.0,
        duration: reduceMotion ? Duration.zero : CleverMotion.micro,
        curve: CleverMotion.easeOut,
        child: content,
      ),
    );

    return widget.expand ? SizedBox(width: double.infinity, child: scaled) : scaled;
  }
}
