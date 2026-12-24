import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/locale_provider.dart';
import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_dimensions.dart';
import '../../../core/theme/clever/clever_typography.dart';
import '../../../core/utils/custom_snackbar.dart';
import '../../auth/utils/auth_guard.dart';
import '../../common/widgets/clever/clever_confirm_sheet.dart';
import '../../common/widgets/clever/clever_form_toggle.dart';
import '../../common/widgets/clever/clever_nav_action_bar.dart';
import '../../common/widgets/clever/clever_rewrite_trigger.dart';
import '../../common/widgets/clever/clever_sheet.dart';
import '../../cv/providers/cv_generation_provider.dart';

/// Shared modal launcher for Career Bank item sheets (experience, education,
/// certification).
Future<T?> showProfileEntrySheet<T>(
  BuildContext context, {
  required Widget child,
}) {
  return showModalBottomSheet<T>(
    context: context,
    useRootNavigator: true,
    useSafeArea: true,
    isScrollControlled: true,
    backgroundColor: CleverColors.bgCanvas,
    isDismissible: true,
    enableDrag: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(CleverRadius.sheet),
      ),
    ),
    builder: (context) => Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: child,
    ),
  );
}

/// Shared unsaved-changes guard when dismissing a Career Bank item sheet.
Future<void> confirmProfileEntryPop(
  BuildContext context, {
  required bool isDirty,
  required VoidCallback onSave,
  required VoidCallback onDiscard,
}) async {
  if (!isDirty) {
    onDiscard();
    return;
  }

  final l10n = AppLocalizations.of(context)!;
  final result = await CleverConfirmSheet.show(
    context,
    title: l10n.cleverConfirmTitle,
    message: l10n.cleverConfirmMessage,
    confirmLabel: l10n.save,
    discardLabel: l10n.cleverConfirmDiscard,
  );
  if (!context.mounted || result == null) return;

  if (result) {
    onSave();
  } else {
    onDiscard();
  }
}

/// Rewrites an entry's description via the CV repository, handling empty input
/// warning and error snackbar feedback. Returns the rewritten text or null.
Future<String?> rewriteProfileEntryDescription({
  required BuildContext context,
  required WidgetRef ref,
  required String text,
  String? instruction,
}) async {
  final l10n = AppLocalizations.of(context)!;
  if (!AuthGuard.check(context, featureTitle: l10n.rewriteAI)) {
    return null;
  }

  if (text.isEmpty) {
    CustomSnackBar.showWarning(context, l10n.fillDescriptionFirst);
    return null;
  }

  try {
    final repository = ref.read(cvRepositoryProvider);
    final locale = ref.read(localeNotifierProvider);
    final contentLocale =
        ref.read(cvCreationProvider).contentLocale ?? locale.languageCode;

    return await repository.rewriteContent(
      text,
      locale: contentLocale,
      instruction: instruction,
    );
  } catch (e) {
    if (context.mounted) {
      CustomSnackBar.showError(
        context,
        AppLocalizations.of(context)!.rewriteFailed('$e'),
      );
    }
    return null;
  }
}

/// Shared shell for Career Bank entry bottom sheets: PopScope, SafeArea,
/// scroll container, Form, ketik/dikte toggle, title, body, and nav bar.
class ProfileEntrySheetScaffold extends StatelessWidget {
  const ProfileEntrySheetScaffold({
    super.key,
    required this.formKey,
    required this.canPopNow,
    required this.isVoiceMode,
    required this.title,
    required this.onVoiceModeChanged,
    required this.onBack,
    required this.onSave,
    required this.body,
  });

  final GlobalKey<FormState> formKey;
  final bool canPopNow;
  final bool isVoiceMode;
  final String title;
  final ValueChanged<bool> onVoiceModeChanged;
  final VoidCallback onBack;
  final VoidCallback onSave;
  final Widget body;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return PopScope(
      canPop: canPopNow,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        onBack();
      },
      child: CleverToastInset(
        bottomOffset: 92,
        child: SafeArea(
          top: false,
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(31, 12, 33, 16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const CleverSheetHandle(),
                      const SizedBox(height: CleverSpacing.space12),
                      CleverFormToggle(
                        activeIndex: isVoiceMode ? 1 : 0,
                        onChanged: (i) => onVoiceModeChanged(i == 1),
                        segments: [
                          CleverToggleSegment(
                            label: l10n.cleverToggleType,
                            icon: Icons.edit_outlined,
                          ),
                          CleverToggleSegment(
                            label: l10n.cleverToggleDictate,
                            icon: Icons.graphic_eq,
                          ),
                        ],
                      ),
                      const SizedBox(height: CleverSpacing.space16),
                      Text(
                        title,
                        style: CleverTypography.h1.copyWith(
                          color: CleverColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  height: 1,
                  color: CleverColors.borderSubtle.withValues(alpha: 0.35),
                ),
                Flexible(
                  child: SingleChildScrollView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.fromLTRB(31, 16, 33, 20),
                    child: body,
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    color: CleverColors.bgCanvas,
                    border: Border(
                      top: BorderSide(
                        color: CleverColors.borderSubtle.withValues(
                          alpha: 0.35,
                        ),
                        width: 1,
                      ),
                    ),
                  ),
                  padding: const EdgeInsets.fromLTRB(31, 12, 33, 20),
                  child: CleverNavActionBar(
                    tone: CleverNavTone.midnight,
                    onBack: onBack,
                    nextLabel: l10n.save,
                    onNext: onSave,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Label + AI rewrite trigger/loading row shared by entry description fields.
class ProfileDescriptionHeader extends StatelessWidget {
  const ProfileDescriptionHeader({
    super.key,
    required this.label,
    required this.isRewriting,
    required this.onRewrite,
  });

  final String label;
  final bool isRewriting;
  final VoidCallback onRewrite;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: CleverTypography.bodySm.copyWith(
              color: CleverColors.textSecondary,
            ),
          ),
        ),
        const SizedBox(width: CleverSpacing.space8),
        if (isRewriting)
          CleverRewriteLoading(
            phrases: [l10n.improving, l10n.rephrasing, l10n.polishing],
          )
        else
          CleverRewriteTrigger(label: l10n.rewriteAI, onTap: onRewrite),
      ],
    );
  }
}
