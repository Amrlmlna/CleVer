import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:clever/l10n/generated/app_localizations.dart';
import '../../common/widgets/clever/clever_confirm_sheet.dart';
import '../../profile/providers/profile_provider.dart';
import '../../onboarding/providers/onboarding_auth_capture_provider.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/utils/custom_snackbar.dart';

class DashboardNavigationHandler {
  static Future<void> onTabTap({
    required BuildContext context,
    required WidgetRef ref,
    required StatefulNavigationShell navigationShell,
    required int index,
  }) async {
    if (index != navigationShell.currentIndex) {
      if (navigationShell.currentIndex == 2) {
        final hasUnsavedChanges = ref
            .read(profileControllerProvider)
            .hasChanges;

        if (hasUnsavedChanges) {
          final l10n = AppLocalizations.of(context)!;
          // null (✕ / scrim) = stay on career bank; true = simpan then
          // leave; false = buang then leave.
          final shouldLeave = await CleverConfirmSheet.show(
            context,
            title: l10n.cleverConfirmTitle,
            message: l10n.cleverConfirmMessage,
            confirmLabel: l10n.save,
            discardLabel: l10n.cleverConfirmDiscard,
          );
          if (shouldLeave == null) return;

          if (shouldLeave) {
            try {
              final saved = await ref
                  .read(profileControllerProvider.notifier)
                  .saveProfile();
              if (!saved) {
                if (context.mounted) {
                  CustomSnackBar.showWarning(context, l10n.requiredField);
                }
                return;
              }
            } catch (_) {
              if (context.mounted) {
                CustomSnackBar.showError(context, l10n.errorGeneric);
              }
              return;
            }
          } else {
            ref.read(profileControllerProvider.notifier).discardChanges();
          }
        }
      }
    }

    if (!context.mounted) return;
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  static void handleOnboardingSuccess({
    required BuildContext context,
    required WidgetRef ref,
  }) {
    // Reset state immediately to avoid duplicate triggers
    ref.read(onboardingAuthCaptureProvider.notifier).state = false;

    // Auth-first onboarding: users completing the panel are always
    // authenticated, so the legacy forced auth wall here is dead. Straight
    // into the momentum flow.
    context.push(AppRoutes.createJobInput);
  }
}
