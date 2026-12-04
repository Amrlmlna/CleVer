import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/clever/clever_colors.dart';
import '../../../../core/theme/clever/clever_typography.dart';
import '../../../../l10n/generated/app_localizations.dart';
import 'clever_lottery_text.dart';
import 'clever_mascot.dart';

/// Minimalist iOS-style AI/operation loading screen: concise status phrase
/// spinning vertically via [CleverLotteryText], Apple [CupertinoActivityIndicator],
/// clean breathing room above the midnight mascot crown, and an optional
/// bottom-left cancel action.
class CleverLoadingScreen extends StatelessWidget {
  const CleverLoadingScreen({
    super.key,
    this.messages = const [],
    this.liveMessage,
    this.showBatal = true,
  });

  final List<String> messages;
  final ValueListenable<String>? liveMessage;

  /// Uncancellable operations (e.g. PDF generation) hide the batal button —
  /// there is nothing to dismiss, the screen just resolves itself.
  final bool showBatal;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final padding = MediaQuery.paddingOf(context);
    final size = MediaQuery.sizeOf(context);

    // Reduce motion: the face renders one still pass, the spinner freezes, and
    // the status line stays static.
    final reduceMotion = MediaQuery.of(context).disableAnimations;

    final mascotTop = padding.top + 136.0;
    final mascotLeft = (size.width - 485) / 2 - 14;

    return Scaffold(
      backgroundColor: CleverColors.bgCanvas,
      body: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          Positioned(
            left: mascotLeft,
            top: mascotTop,
            child: CleverMascot(
              variant: CleverMascotVariant.authLoading,
              repeat: !reduceMotion,
            ),
          ),
          Positioned(
            left: 24,
            right: 24,
            top: padding.top + 28,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CleverLotteryText(
                  messages: messages,
                  liveMessage: liveMessage,
                  enabled: !reduceMotion,
                  slotHeight: 34,
                  style: CleverTypography.h4.copyWith(
                    color: CleverColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 14),
                CupertinoActivityIndicator(
                  radius: 13,
                  animating: !reduceMotion,
                  color: CleverColors.surfaceInverse,
                ),
              ],
            ),
          ),
          if (showBatal)
            Positioned(
              left: 36,
              bottom: 32 + padding.bottom,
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
