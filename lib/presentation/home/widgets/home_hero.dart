import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lottie/lottie.dart';
import 'package:clever/l10n/generated/app_localizations.dart';

import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_typography.dart';
import '../../auth/providers/auth_state_provider.dart';
import '../../common/widgets/notification_bell_button.dart';
import '../../common/widgets/profile_avatar.dart';

/// Navy hero: bell + avatar on top, greeting, and the mascot face (the same
/// Lottie animation the sign-in screens use, played face-only).
class HomeHero extends ConsumerWidget {
  final double height;
  final double bottomBleed;

  const HomeHero({
    super.key,
    required this.height,
    this.bottomBleed = 0,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final displayName = ref.watch(userDisplayNameProvider);
    final gradientHeight = height * 0.42 + bottomBleed;
    final bleedStop =
        gradientHeight > 0 ? (bottomBleed / gradientHeight).clamp(0.0, 1.0) : 0.0;
    final fadeEndStop = (bleedStop + (1 - bleedStop) * 0.55).clamp(0.0, 1.0);

    return SizedBox(
      height: height + bottomBleed,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Blue glow rising from the cream sheet boundary (Figma 704:1162),
          // extending under the sheet's rounded top corners when bottomBleed > 0.
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              height: gradientHeight,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    CleverColors.bgOnboarding,
                    CleverColors.bgOnboarding,
                    CleverColors.bgOnboarding.withValues(alpha: 0),
                  ],
                  stops: [0, bleedStop, fadeEndStop],
                ),
              ),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: height,
            child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const NotificationBellButton(),
                      const ProfileAvatar(),
                    ],
                  ),
                  const SizedBox(height: 26),
                  Text(
                    displayName == null || displayName.isEmpty
                        ? l10n.homeGreetingFallback
                        : l10n.homeGreeting(displayName),
                    style: CleverTypography.h1.copyWith(
                      color: CleverColors.textOnInverse,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 51),
                  Center(
                    child: RepaintBoundary(
                      child: Lottie.asset(
                        'assets/Lottie/SignInFormAuthLoadingAnimatedFace.json',
                        width: 160,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            ),
          ),
        ],
      ),
    );
  }
}
