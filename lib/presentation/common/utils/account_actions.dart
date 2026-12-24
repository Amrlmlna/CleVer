import 'package:cached_network_image/cached_network_image.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:clever/core/utils/custom_snackbar.dart';

import '../../../core/providers/notification_provider.dart';
import '../../../core/services/notification_service.dart';
import '../../../core/services/payment_service.dart';
import '../../../core/router/app_routes.dart';
import '../../auth/providers/auth_state_provider.dart';
import '../../auth/widgets/delete_account_sheet.dart';
import '../../cover_letter/providers/cover_letter_provider.dart';
import '../../cv/providers/cv_generation_provider.dart';
import '../../drafts/providers/completed_cv_provider.dart';
import '../../drafts/providers/completed_cv_sync_provider.dart';
import '../../drafts/providers/draft_provider.dart';
import '../../drafts/providers/draft_sync_provider.dart';
import '../../onboarding/providers/clever_welcome_provider.dart';
import '../../onboarding/providers/onboarding_provider.dart';
import '../../profile/providers/profile_provider.dart';
import '../../profile/providers/profile_sync_provider.dart';
import '../widgets/clever/clever_confirm_sheet.dart';
import '../../templates/providers/template_provider.dart';
import '../../wallet/providers/transaction_provider.dart';

/// Account lifecycle actions (sign-out, account deletion, local-state wipe)
/// shared by Profile Settings and tests.
abstract final class AccountActions {
  static const List<String> _transientPrefsKeys = [
    'onboarding_form_draft',
    'clever_welcome_state_v1',
    'draft_job_title',
    'draft_job_company',
    'draft_job_desc',
  ];

  static Future<void> clearLocalUserData(
    ProviderContainer container, {
    bool keepProfileAndLibrary = false,
    String? uid,
  }) async {
    final photoUrl = container.read(masterProfileProvider)?.photoUrl;
    await container.read(onboardingProvider.notifier).resetOnboarding();
    await container.read(profileSyncProvider).clearLocalCache();
    await container.read(draftSyncProvider).clearLocalCache();
    container.read(completedCVSyncProvider).clearLocalCache();
    await container.read(coverLetterSyncProvider).clearLocalCache();

    final prefs = await SharedPreferences.getInstance();
    for (final key in _transientPrefsKeys) {
      await prefs.remove(key);
    }
    if (uid != null && uid.isNotEmpty) {
      await prefs.remove('application_reminder_opt_in_$uid');
    }

    await container.read(cleverWelcomeProvider.notifier).reset();
    container.read(notificationProvider.notifier).clearAll();
    container.invalidate(transactionHistoryProvider);
    container.invalidate(templatesProvider);
    container.invalidate(cvCreationProvider);
    container.invalidate(onboardingFormProvider);

    if (!keepProfileAndLibrary) {
      await container.read(masterProfileProvider.notifier).clearProfile();
      await container.read(draftsProvider.notifier).clearAll();
      await container.read(completedCVProvider.notifier).clearAllLocal();
      await container.read(coverLettersProvider.notifier).clearAllLocal();
      container.invalidate(profileControllerProvider);
      try {
        if (photoUrl != null && photoUrl.isNotEmpty) {
          await CachedNetworkImage.evictFromCache(photoUrl);
        }
        PaintingBinding.instance.imageCache.clear();
      } catch (_) {}
    }
  }

  static Future<void> signOut(BuildContext context, WidgetRef ref) async {
    final container = ProviderScope.containerOf(context, listen: false);
    final rootNav = Navigator.of(context, rootNavigator: true);
    final router = GoRouter.of(context);

    await NotificationService.unregisterApplicationReminderDevice();
    await container.read(authRepositoryProvider).signOut();
    await clearLocalUserData(container, keepProfileAndLibrary: false);

    if (rootNav.mounted && rootNav.canPop()) {
      rootNav.popUntil((route) => route.isFirst);
    }
    router.go(AppRoutes.onboarding);
  }

  static Future<void> confirmAndSignOut(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await CleverConfirmSheet.show(
      context,
      title: l10n.logOutConfirmTitle,
      message: l10n.logOutConfirmMessage,
      confirmLabel: l10n.logOut,
    );
    if (confirmed != true || !context.mounted) return;
    await signOut(context, ref);
  }

  static Future<void> showDeleteAccountFlow(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final container = ProviderScope.containerOf(context, listen: false);
    final rootNav = Navigator.of(context, rootNavigator: true);
    final router = GoRouter.of(context);
    final uid = fb.FirebaseAuth.instance.currentUser?.uid;

    // Try fresh fetch for destructive action; fall back to cached value when offline.
    final templates = await (() async {
      try {
        return await ref.refresh(templatesProvider.future);
      } catch (_) {
        return ref.read(templatesProvider).valueOrNull ?? const [];
      }
    })();
    final isSubscribed = templates.any((t) => t.isSubscribed);

    if (!context.mounted) return;
    final l10n = AppLocalizations.of(context)!;
    final authRepo = container.read(authRepositoryProvider);

    await DeleteAccountSheet.show(
      context,
      isSubscribed: isSubscribed,
      onManageSubscription: () =>
          PaymentService.openSubscriptionManagement(context),
      onReauthenticatePassword: authRepo.reauthenticateWithPassword,
      onReauthenticateGoogle: authRepo.reauthenticateWithGoogle,
      onConfirmDelete: ({
        required bool confirmSubscriptionLoss,
        required bool keepLocalData,
      }) async {
        await authRepo.deleteAccount(
          confirmSubscriptionLoss: confirmSubscriptionLoss,
        );
        await clearLocalUserData(
          container,
          keepProfileAndLibrary: keepLocalData,
          uid: uid,
        );
        if (context.mounted) {
          CustomSnackBar.showSuccess(context, l10n.accountDeletedGoodbye);
        }
        if (rootNav.mounted && rootNav.canPop()) {
          rootNav.popUntil((route) => route.isFirst);
        }
        router.go(AppRoutes.signup);
      },
    );
  }
}
