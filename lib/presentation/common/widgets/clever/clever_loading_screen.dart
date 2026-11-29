import 'package:flutter/material.dart';
import 'package:flutter_micro_interactions/flutter_micro_interactions.dart';

import '../../../../core/theme/clever/clever_colors.dart';
import '../../../../core/theme/clever/clever_typography.dart';
import '../../../../l10n/generated/app_localizations.dart';
import 'clever_mascot.dart';

/// AI-operation loading screen per staging (AITailoringLoading 783:2362):
/// the same composition as the post-auth loading page (midnight mascot,
/// title, spinner, "batal" bottom-left), with the title replaced by the
/// caller's rotating pipeline messages typed out via the micro-interactions
/// kit. Shared by the tailor and job-scan (OCR) flows — pass your own
/// [messages].
///
/// "batal" only dismisses the screen — the operation keeps running; the
/// caller detects the early dismissal through its push future and skips
/// the follow-up navigation (see JobInputController).
///
/// The messages rotate on the typewriter loop; when the backend later
/// exposes real progress phases the same widget can be driven through
/// TypewriterController instead of looping.
class CleverLoadingScreen extends StatelessWidget {
  const CleverLoadingScreen({
    super.key,
    required this.messages,
    this.showBatal = true,
  });

  final List<String> messages;

  /// Uncancellable operations (e.g. PDF generation) hide the batal button —
  /// there is nothing to dismiss, the screen just resolves itself.
  final bool showBatal;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    // Reduce motion: the face renders one still pass and the messages stop
    // looping (a single static message remains readable).
    final reduceMotion = MediaQuery.of(context).disableAnimations;

    return Scaffold(
      backgroundColor: CleverColors.bgCanvas,
      body: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          Positioned(
            left: -56,
            top: 107,
            child: CleverMascot(
              variant: CleverMascotVariant.authLoading,
              repeat: !reduceMotion,
            ),
          ),
          Positioned(
            left: 24,
            right: 24,
            top: 67,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Long messages wrap to a second line, so the spinner sits
                // in the same column instead of at a fixed y (staging drew
                // the placeholder one-line at y67 with the loader at 137).
                TypewriterText(
                  strings: messages,
                  loop: !reduceMotion,
                  enabled: !reduceMotion,
                  textAlign: TextAlign.center,
                  style: CleverTypography.h1.copyWith(
                    color: CleverColors.textPrimary,
                  ),
                  cursorColor: CleverColors.textPrimary,
                ),
                const SizedBox(height: 24),
                const SizedBox(
                  width: 50,
                  height: 47,
                  child: CircularProgressIndicator(
                    strokeWidth: 5,
                    color: CleverColors.surfaceInverse,
                  ),
                ),
              ],
            ),
          ),
          if (showBatal)
            Positioned(
              left: 52,
              bottom: 60,
              child: TextButton(
                onPressed: () => Navigator.of(context).maybePop(),
                style: TextButton.styleFrom(
                  foregroundColor: CleverColors.textOnDark,
                  padding: EdgeInsets.zero,
                ),
                child: Text(
                  l10n.cancel,
                  style: CleverTypography.bodyStrong.copyWith(
                    color: CleverColors.textOnDark,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
