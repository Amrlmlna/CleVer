import 'package:flutter/material.dart';
import '../../../core/services/feedback_service.dart';
import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_dimensions.dart';
import '../../../core/theme/clever/clever_motion.dart';
import '../../../core/theme/clever/clever_typography.dart';
import 'clever/clever_button.dart';
import 'clever/clever_sheet.dart';

class SuccessBottomSheet extends StatelessWidget {
  final String title;
  final String message;
  final String buttonText;
  final VoidCallback onConfirm;

  const SuccessBottomSheet({
    super.key,
    required this.title,
    required this.message,
    this.buttonText = 'OK',
    required this.onConfirm,
  });

  static Future<void> show({
    required BuildContext context,
    required String title,
    required String message,
    String buttonText = 'OK',
    required VoidCallback onConfirm,
  }) {
    CleverFeedback.celebrate();
    return showModalBottomSheet(
      context: context,
      useRootNavigator: true,
      backgroundColor: CleverColors.bgCanvas,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(CleverRadius.sheet),
        ),
      ),
      builder: (_) => SuccessBottomSheet(
        title: title,
        message: message,
        buttonText: buttonText,
        onConfirm: onConfirm,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = CleverMotion.reduceMotion(context);
    return CleverSheet(
      showHandle: true,
      handleColor: CleverColors.surfaceInverse.withValues(alpha: 0.25),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(40, 0, 40, CleverSpacing.space32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: CleverSpacing.space12),
              Center(
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: reduceMotion ? 1.0 : 0.0, end: 1.0),
                  duration: reduceMotion
                      ? Duration.zero
                      : const Duration(milliseconds: 220),
                  curve: CleverMotion.easeOut,
                  builder: (context, value, child) => Opacity(
                    opacity: value,
                    child: Transform.scale(
                      scale: reduceMotion ? 1.0 : 0.88 + 0.12 * value,
                      child: child,
                    ),
                  ),
                  child: Container(
                    width: 64,
                    height: 64,
                    decoration: const BoxDecoration(
                      color: CleverColors.surfaceInverse,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      color: CleverColors.textOnDark,
                      size: 36,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: CleverSpacing.space24),
              Text(
                title,
                textAlign: TextAlign.center,
                style: CleverTypography.h3.copyWith(
                  color: CleverColors.textPrimary,
                ),
              ),
              const SizedBox(height: CleverSpacing.space12),
              Text(
                message,
                textAlign: TextAlign.center,
                style: CleverTypography.body.copyWith(
                  color: CleverColors.textSecondary,
                ),
              ),
              const SizedBox(height: CleverSpacing.space32),
              CleverButton(
                label: buttonText,
                onTap: () {
                  Navigator.pop(context);
                  onConfirm();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
