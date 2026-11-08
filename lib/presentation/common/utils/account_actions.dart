import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:clever/core/utils/custom_snackbar.dart';

import '../../auth/widgets/email_verification_bottom_sheet.dart';
import '../../auth/widgets/delete_account_verification_content.dart';
import '../../profile/providers/profile_provider.dart';
import '../../templates/providers/template_provider.dart';

/// Destructive account actions shared by the legacy avatar dropdown and the
/// new Profile Settings page. Behavior must stay identical in both entries.
abstract final class AccountActions {
  static Future<void> showDeleteAccountFlow(
    BuildContext context,
    WidgetRef ref,
  ) async {
    bool keepData = true;

    // Force fresh fetch — never use stale cache for destructive actions
    final templates = await ref.refresh(templatesProvider.future);
    final isSubscribed = templates.any((t) => t.isSubscribed);

    if (!context.mounted) return;
    final l10n = AppLocalizations.of(context)!;

    final description = isSubscribed
        ? "${l10n.subscriptionWarning}\n\n${l10n.deleteAccountWarning}"
        : l10n.deleteAccountWarning;

    await EmailVerificationBottomSheet.show(
      context,
      title: l10n.deleteAccountQuestion,
      description: description,
      icon: isSubscribed
          ? Icons.warning_amber_rounded
          : Icons.delete_sweep_rounded,
      extensionContent: StatefulBuilder(
        builder: (context, setInternalState) =>
            DeleteAccountVerificationContent(
              keepLocalData: keepData,
              onRetentionChanged: (val) {
                setInternalState(() => keepData = val);
              },
            ),
      ),
      onVerified: () async {
        try {
          await ref
              .read(profileControllerProvider.notifier)
              .deleteAccount(
                keepLocalData: keepData,
                confirmSubscriptionLoss: isSubscribed,
              );
          if (!context.mounted) return;
          CustomSnackBar.showSuccess(context, l10n.accountDeletedGoodbye);
          context.go('/signup');
        } catch (e) {
          if (!context.mounted) return;
          CustomSnackBar.showError(
            context,
            l10n.accountDeleteError(e.toString()),
          );
        }
      },
    );
  }
}
