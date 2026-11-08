import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';
import 'package:clever/l10n/generated/app_localizations.dart';

import '../../../core/providers/notification_provider.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_typography.dart';
import '../../auth/providers/auth_state_provider.dart';
import '../../common/widgets/tinted_asset_icon.dart';
import 'home_avatar.dart';

/// Navy hero: bell + avatar on top, greeting, and the mascot face (the same
/// Lottie animation the sign-in screens use, played face-only).
class HomeHero extends ConsumerWidget {
  final double height;

  const HomeHero({super.key, required this.height});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final displayName = ref.watch(userDisplayNameProvider);
    final unreadCount = ref.watch(unreadNotificationCountProvider);

    return SizedBox(
      height: height,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Blue glow rising from the cream sheet boundary (Figma 704:1162).
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              height: height * 0.42,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    CleverColors.bgOnboarding,
                    CleverColors.bgOnboarding.withValues(alpha: 0),
                  ],
                  stops: const [0, 0.55],
                ),
              ),
            ),
          ),
          SafeArea(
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
                      _NotificationBell(unreadCount: unreadCount),
                      const HomeAvatar(),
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
                    child: Lottie.asset(
                      'assets/Lottie/SignInFormAuthLoadingAnimatedFace.json',
                      width: 160,
                      fit: BoxFit.contain,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NotificationBell extends StatelessWidget {
  final int unreadCount;

  const _NotificationBell({required this.unreadCount});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(minWidth: 38, minHeight: 38),
      onPressed: () => context.push(AppRoutes.notifications),
      icon: Stack(
        clipBehavior: Clip.none,
        children: [
          const TintedAssetIcon(
            asset: 'assets/images/home/ic_bell.png',
            color: CleverColors.textOnInverse,
          ),
          if (unreadCount > 0)
            Positioned(
              right: -4,
              top: -4,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 4,
                  vertical: 2,
                ),
                constraints: const BoxConstraints(
                  minWidth: 18,
                  minHeight: 18,
                ),
                decoration: BoxDecoration(
                  color: CleverColors.bgDanger,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: CleverColors.textOnInverse,
                    width: 1.5,
                  ),
                ),
                child: Text(
                  unreadCount > 9 ? '9+' : '$unreadCount',
                  style: const TextStyle(
                    color: CleverColors.textOnInverse,
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
