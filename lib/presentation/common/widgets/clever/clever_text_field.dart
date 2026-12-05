import 'package:flutter/material.dart';

import '../../../../core/theme/clever/clever_colors.dart';
import '../../../../core/theme/clever/clever_dimensions.dart';
import '../../../../core/theme/clever/clever_typography.dart';

/// The surface a field sits on, which decides its fill, ink and focus ring.
///
/// - [outline] a plain field on the canvas (auth screens).
/// - [filled] the warm field kept for the auth / university pickers.
/// - [inset] a raised field on a cream sheet (the panel's form sheets).
/// - [onPanel] a field on the midnight panel sheet.
/// - [raised] the milk field used by the profile skills sheet.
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

  @override
  State<CleverTextField> createState() => _CleverTextFieldState();
}

class _CleverTextFieldState extends State<CleverTextField> {
  late bool _obscured = widget.obscureText;

  @override
  void didUpdateWidget(CleverTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.obscureText != widget.obscureText) {
      _obscured = widget.obscureText;
    }
  }

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(
      widget.surface == CleverFieldSurface.outline
          ? CleverRadius.field
          : CleverRadius.button,
    );
    InputBorder border(Color color, double width) => OutlineInputBorder(
      borderRadius: radius,
      borderSide: BorderSide(color: color, width: width),
    );

    final fill = switch (widget.surface) {
      CleverFieldSurface.outline => CleverColors.bgCanvas,
      CleverFieldSurface.filled => CleverColors.surfaceField,
      CleverFieldSurface.inset => CleverColors.surfaceSelected,
      CleverFieldSurface.onPanel => CleverColors.bgCanvas,
      CleverFieldSurface.raised => CleverColors.surfaceRaised,
    };
    final hintColor = switch (widget.surface) {
      CleverFieldSurface.outline => CleverColors.textSecondary.withValues(
        alpha: 0.55,
      ),
      _ => CleverColors.textPrimary.withValues(alpha: 0.6),
    };
    // On the midnight panel sheet the field ink is midnight; everywhere else
    // the cursor and prefix icon follow the inverse surface.
    final onPanel = widget.surface == CleverFieldSurface.onPanel;
    final controlColor = onPanel
        ? CleverColors.textPrimary
        : CleverColors.surfaceInverse;
    final enabledBorder = widget.surface == CleverFieldSurface.outline
        ? border(CleverColors.surfaceInverse, CleverStrokes.hairline)
        : border(Colors.transparent, CleverStrokes.hairline);
    // The panel fields keep a midnight focus ring; the auth surfaces keep
    // their original warm one.
    final focusColor = switch (widget.surface) {
      CleverFieldSurface.inset || CleverFieldSurface.onPanel =>
        CleverColors.textPrimary,
      _ => CleverColors.bgAction,
    };

    return TextFormField(
      controller: widget.controller,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      enabled: widget.enabled,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      validator: widget.validator,
      onFieldSubmitted: widget.onSubmitted,
      obscureText: _obscured,
      cursorColor: controlColor,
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
            : Icon(widget.prefixIcon, size: 22, color: controlColor),
        suffixIcon: widget.obscureText
            ? IconButton(
                onPressed: () => setState(() => _obscured = !_obscured),
                icon: Icon(
                  _obscured ? Icons.visibility : Icons.visibility_off,
                  size: 20,
                  color: controlColor,
                ),
              )
            : widget.suffixIcon,
        filled: true,
        fillColor: fill,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 22,
          vertical: 16,
        ),
        border: enabledBorder,
        enabledBorder: enabledBorder,
        focusedBorder: border(focusColor, CleverStrokes.focus),
        errorBorder: border(CleverColors.textDanger, CleverStrokes.focus),
        focusedErrorBorder: border(
          CleverColors.textDanger,
          CleverStrokes.focus,
        ),
      ),
    );
  }
}
