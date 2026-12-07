import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_typography.dart';
import '../../../domain/entities/app_user.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/widgets/clever/clever_lottery_text.dart';
import '../../common/widgets/clever/clever_mascot.dart';
import '../../onboarding/providers/onboarding_provider.dart';
import '../../profile/providers/master_profile_provider.dart';
import '../../profile/providers/profile_sync_provider.dart';
import '../providers/auth_state_provider.dart';

/// Post-auth loading screen ("SignInFormLoading"). Waits for the Firebase
/// auth state and routes onward: completed onboarding → home (legacy users
/// arriving through the auth wall), existing accounts with a cloud profile
/// → home directly (their data is already set), fresh accounts → the
/// welcome questionnaire.
class CleverAuthLoadingPage extends ConsumerStatefulWidget {
  const CleverAuthLoadingPage({super.key});

  @override
  ConsumerState<CleverAuthLoadingPage> createState() =>
      _CleverAuthLoadingPageState();
}

class _CleverAuthLoadingPageState extends ConsumerState<CleverAuthLoadingPage> {
  bool _navigated = false;
  bool _cancelled = false;

  Future<void> _handleCancel() async {
    if (_cancelled) return;
    _cancelled = true;
    try {
      await ref.read(authRepositoryProvider).signOut();
    } catch (_) {}
    if (mounted) {
      context.go(AppRoutes.onboarding);
    }
  }

  Future<void> _navigateIfSignedIn(AppUser? user) async {
    if (user == null || _navigated || _cancelled || !mounted) return;
    _navigated = true;

    final onboarded = ref.read(onboardingProvider);
    var route = AppRoutes.onboardingSteps;

    if (onboarded) {
      route = AppRoutes.home;
    } else {
      // Auth-first: an existing account may already carry a complete
      // profile from another device or the legacy flow. Pull it and skip
      // the questionnaire when it has real data. If the fetch fails
      // (offline, Firebase hiccup), degrade to onboarding — the profile
      // heartbeat merges the cloud data in the background either way.
      try {
        await ref.read(profileSyncProvider).initialCloudFetch(user.uid);
      } catch (_) {}

      if (!mounted || _cancelled) return;
      final profile = ref.read(masterProfileProvider);
      final hasCloudProfile =
          profile != null &&
          (profile.fullName.isNotEmpty ||
              profile.experience.isNotEmpty ||
              profile.education.isNotEmpty ||
              profile.certifications.isNotEmpty ||
              profile.skills.isNotEmpty);

      if (hasCloudProfile) {
        await ref.read(onboardingProvider.notifier).completeOnboarding();
        route = AppRoutes.home;
      }
    }

    if (!mounted || _cancelled) return;
    context.go(route);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final padding = MediaQuery.paddingOf(context);
    final size = MediaQuery.sizeOf(context);
    final reduceMotion = MediaQuery.of(context).disableAnimations;

    final mascotTop = padding.top + 136.0;
    final mascotLeft = (size.width - 485) / 2 - 14;

    // The auth state may already be resolved when this screen opens.
    final current = ref.watch(authStateProvider).value;
    if (current != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _navigateIfSignedIn(current);
      });
    }
    ref.listen<AsyncValue<AppUser?>>(authStateProvider, (_, next) {
      _navigateIfSignedIn(next.value);
    });

    return PopScope(
      canPop: false,
      child: Scaffold(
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
                  messages: [
                    l10n.authLoadingVerifying,
                    l10n.authLoadingSyncingBank,
                    l10n.authLoadingPreparing,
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
          Positioned(
            left: 36,
            bottom: 32 + padding.bottom,
            child: TextButton(
              onPressed: _handleCancel,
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
      ),
    );
  }
}
