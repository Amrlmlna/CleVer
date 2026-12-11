import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

import '../../../../core/theme/clever/clever_colors.dart';
import '../../../../core/theme/clever/clever_dimensions.dart';
import '../../../../core/theme/clever/clever_motion.dart';
import '../../../../core/theme/clever/clever_typography.dart';

/// The surface a field sits on, which decides its fill, ink and idle border.
///
/// - [outline] a plain field on the canvas (auth, forms, multiline textareas).
/// - [filled] the warm field kept for the auth / university pickers.
/// - [inset] a raised field on a cream sheet (the panel's form sheets).
/// - [onPanel] a field on the midnight panel sheet.
/// - [raised] the milk field used by raised cards and sheets.
enum CleverFieldSurface { outline, filled, inset, onPanel, raised }

class CleverTextField extends StatefulWidget {
  const CleverTextField({
    super.key,
    required this.hintText,
    this.controller,
    this.surface = CleverFieldSurface.outline,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.validator,
    this.prefixIcon,
    this.suffixIcon,
    this.focusNode,
    this.onSubmitted,
    this.onChanged,
    this.onTap,
    this.readOnly = false,
    this.maxLines = 1,
    this.enabled = true,
    this.autofocus = false,
    this.unfocusOnTapOutside = true,
    this.scrollPadding = const EdgeInsets.fromLTRB(20, 24, 20, 120),
  });

  final String hintText;
  final TextEditingController? controller;
  final CleverFieldSurface surface;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final String? Function(String?)? validator;
  final IconData? prefixIcon;
  final Widget? suffixIcon;
  final FocusNode? focusNode;
  final ValueChanged<String>? onSubmitted;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onTap;
  final bool readOnly;
  final int maxLines;
  final bool enabled;
  final bool autofocus;
  final bool unfocusOnTapOutside;
  final EdgeInsets scrollPadding;

  @override
  State<CleverTextField> createState() => _CleverTextFieldState();
}

class _CleverTextFieldState extends State<CleverTextField>
    with SingleTickerProviderStateMixin {
  late bool _obscured = widget.obscureText;
  FocusNode? _localFocusNode;
  bool _wasFocused = false;
  bool _reduceMotion = false;

  late final AnimationController _focusController = AnimationController(
    vsync: this,
    duration: CleverMotion.micro,
  );
  late final CurvedAnimation _focusCurve = CurvedAnimation(
    parent: _focusController,
    curve: CleverMotion.easeOut,
    reverseCurve: CleverMotion.exitCurve,
  );

  FocusNode get _effectiveFocusNode =>
      widget.focusNode ?? (_localFocusNode ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _wasFocused = _effectiveFocusNode.hasFocus;
    if (_wasFocused) {
      _focusController.value = 1.0;
    }
    _effectiveFocusNode.addListener(_handleFocusChange);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = CleverMotion.reduceMotion(context);
  }

  @override
  void didUpdateWidget(CleverTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.obscureText != widget.obscureText) {
      _obscured = widget.obscureText;
    }
    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _localFocusNode)?.removeListener(
        _handleFocusChange,
      );
      if (widget.focusNode != null) {
        _localFocusNode?.dispose();
        _localFocusNode = null;
      }
      final current = _effectiveFocusNode;
      _wasFocused = current.hasFocus;
      _focusController.value = _wasFocused ? 1.0 : 0.0;
      current.addListener(_handleFocusChange);
    }
  }

  @override
  void dispose() {
    (widget.focusNode ?? _localFocusNode)?.removeListener(_handleFocusChange);
    _localFocusNode?.dispose();
    _focusCurve.dispose();
    _focusController.dispose();
    super.dispose();
  }

  void _handleFocusChange() {
    final hasFocus = _effectiveFocusNode.hasFocus;
    if (hasFocus == _wasFocused) return;
    _wasFocused = hasFocus;
    if (_reduceMotion) {
      _focusController.value = hasFocus ? 1.0 : 0.0;
    } else if (hasFocus) {
      _focusController.forward();
    } else {
      _focusController.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMultiline = !widget.obscureText && widget.maxLines > 1;
    final radius = BorderRadius.circular(
      (widget.surface == CleverFieldSurface.outline || isMultiline)
          ? CleverRadius.field
          : CleverRadius.button,
    );

    InputBorder border(Color color, double width) => OutlineInputBorder(
      borderRadius: radius,
      borderSide: BorderSide(color: color, width: width),
    );

    final idleFill = switch (widget.surface) {
      CleverFieldSurface.outline => CleverColors.bgCanvas,
      CleverFieldSurface.filled => CleverColors.surfaceField,
      CleverFieldSurface.inset => CleverColors.surfaceSelected,
      CleverFieldSurface.onPanel => CleverColors.bgCanvas,
      CleverFieldSurface.raised => CleverColors.surfaceRaised,
    };
    final focusedFill = switch (widget.surface) {
      CleverFieldSurface.outline => Color.lerp(
        CleverColors.bgCanvas,
        CleverColors.surfaceRaised,
        0.55,
      )!,
      CleverFieldSurface.onPanel => CleverColors.bgCanvas,
      _ => CleverColors.surfaceRaised,
    };

    final hintColor = switch (widget.surface) {
      CleverFieldSurface.outline => CleverColors.textSecondary.withValues(
        alpha: 0.55,
      ),
      _ => CleverColors.textPrimary.withValues(alpha: 0.55),
    };

    final idleBorderColor = widget.surface == CleverFieldSurface.outline
        ? CleverColors.surfaceInverse.withValues(alpha: 0.24)
        : CleverColors.surfaceInverse.withValues(alpha: 0.10);
    const activeFocusColor = CleverColors.surfaceInverse;

    return AnimatedBuilder(
      animation: _focusCurve,
      builder: (context, _) {
        final t = _focusCurve.value;
        final borderColor = Color.lerp(idleBorderColor, activeFocusColor, t)!;
        final borderWidth = lerpDouble(CleverStrokes.hairline, 1.75, t)!;
        final fillColor = Color.lerp(idleFill, focusedFill, t)!;
        final iconColor = Color.lerp(
          CleverColors.textSecondary,
          activeFocusColor,
          t,
        )!;
        final currentBorder = border(borderColor, borderWidth);

        return TextFormField(
          controller: widget.controller,
          focusNode: _effectiveFocusNode,
          autofocus: widget.autofocus,
          enabled: widget.enabled,
          keyboardType: widget.keyboardType,
          textInputAction: widget.textInputAction,
          validator: widget.validator,
          onFieldSubmitted: widget.onSubmitted,
          obscureText: _obscured,
          cursorColor: activeFocusColor,
          cursorWidth: 2.0,
          cursorRadius: const Radius.circular(2),
          scrollPadding: widget.scrollPadding,
          onTapOutside: widget.unfocusOnTapOutside
              ? (_) => FocusManager.instance.primaryFocus?.unfocus()
              : null,
          onChanged: widget.onChanged,
          onTap: widget.onTap,
          readOnly: widget.readOnly,
          maxLines: widget.obscureText ? 1 : widget.maxLines,
          style: CleverTypography.body.copyWith(
            color: CleverColors.textPrimary,
          ),
          decoration: InputDecoration(
            hintText: widget.hintText,
            hintStyle: CleverTypography.body.copyWith(color: hintColor),
            errorStyle: CleverTypography.caption.copyWith(
              color: CleverColors.textDanger,
            ),
            prefixIcon: widget.prefixIcon == null
                ? null
                : Icon(widget.prefixIcon, size: 22, color: iconColor),
            suffixIcon: widget.obscureText
                ? IconButton(
                    onPressed: () => setState(() => _obscured = !_obscured),
                    icon: Icon(
                      _obscured ? Icons.visibility : Icons.visibility_off,
                      size: 20,
                      color: iconColor,
                    ),
                  )
                : widget.suffixIcon,
            filled: true,
            fillColor: fillColor,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 22,
              vertical: 16,
            ),
            border: currentBorder,
            enabledBorder: currentBorder,
            focusedBorder: currentBorder,
            errorBorder: border(CleverColors.textDanger, CleverStrokes.focus),
            focusedErrorBorder: border(
              CleverColors.textDanger,
              CleverStrokes.focus,
            ),
          ),
        );
      },
    );
  }
}
