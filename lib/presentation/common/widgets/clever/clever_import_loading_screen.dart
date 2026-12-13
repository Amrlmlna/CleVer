import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lottie/lottie.dart';

import '../../../../core/theme/clever/clever_colors.dart';
import '../../../../core/theme/clever/clever_typography.dart';
import '../../../../l10n/generated/app_localizations.dart';
import 'clever_lottery_text.dart';

/// Handle returned by [CleverImportLoadingScreen.push] to safely dismiss the
/// loading route from the root navigator even if the user already dismissed it
/// via "batal" / system back.
class CleverImportLoadingHandle {
  CleverImportLoadingHandle._(this._navigator, this._route);

  final NavigatorState _navigator;
  final Route<void> _route;
  bool _dismissed = false;

  void dismiss() {
    if (_dismissed || !_navigator.mounted || !_route.isActive) return;
    _dismissed = true;
    if (_route.isCurrent) {
      _navigator.pop();
    } else {
      _navigator.removeRoute(_route);
    }
  }
}

/// Import loading per staging (ImportCVLoading 546:7941 / ImportKHSLoading
/// 546:7986): concise rotating status + Apple [CupertinoActivityIndicator] on
/// cream, the scalloped mascot body bleeding off the bottom with the animated
/// face, and a "batal" text bottom-left that dismisses the screen (the import
/// itself keeps running and reports when done).
class CleverImportLoadingScreen extends StatelessWidget {
  const CleverImportLoadingScreen({super.key, this.messages});

  final List<String>? messages;

  /// Pushes [CleverImportLoadingScreen] onto the root navigator so shell
  /// bottom navigation / floating action buttons are covered.
  static CleverImportLoadingHandle push(
    BuildContext context, {
    List<String>? messages,
  }) {
    final navigator = Navigator.of(context, rootNavigator: true);
    final route = MaterialPageRoute<void>(
      builder: (_) => CleverImportLoadingScreen(messages: messages),
    );
    final handle = CleverImportLoadingHandle._(navigator, route);
    unawaited(navigator.push(route).whenComplete(() => handle._dismissed = true));
    return handle;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final size = MediaQuery.sizeOf(context);
    final padding = MediaQuery.paddingOf(context);
    final reduceMotion = MediaQuery.of(context).disableAnimations;

    // Design-space fractions (402×874):
    // body SVG 402×651 bottom-anchored; face 241×249 at x68, its top
    // 63.14/650.14 into the body.
    final bodyHeight = size.width * 651 / 402;
    final faceWidth = size.width * 241 / 402;
    final faceHeight = faceWidth * 249 / 241;
    final faceTopInBodyFraction = 63.143 / 650.143;

    return Scaffold(
      backgroundColor: CleverColors.bgCanvas,
      body: Stack(
        children: [
          Positioned(
            left: 0,
            bottom: 0,
            width: size.width,
            height: bodyHeight,
            child: SvgPicture.asset(
              'assets/ComplexShape/ImportBodyShape.svg',
              width: size.width,
              fit: BoxFit.fill,
            ),
          ),
          Positioned(
            left: size.width * 68 / 402,
            bottom: bodyHeight * (1 - faceTopInBodyFraction) - faceHeight,
            width: faceWidth,
            height: faceHeight,
            child: Lottie.asset(
              'assets/Lottie/ImportAnimatedFace.json',
              repeat: !reduceMotion,
            ),
          ),
          SafeArea(
            bottom: false,
            child: Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: const EdgeInsets.only(top: 28, left: 24, right: 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CleverLotteryText(
                      messages:
                          messages ??
                          [
                            l10n.importCvReading,
                            l10n.importCvExtractingHistory,
                            l10n.importCvDetectingSkills,
                            l10n.importCvFillingBank,
                          ],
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
            ),
          ),
          Positioned(
            left: 36,
            bottom: 32 + padding.bottom,
            child: TextButton(
              onPressed: () => Navigator.of(context).maybePop(),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                minimumSize: const Size(64, 44),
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
