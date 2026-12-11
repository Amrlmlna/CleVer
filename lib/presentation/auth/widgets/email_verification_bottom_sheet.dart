import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_dimensions.dart';
import '../../../core/theme/clever/clever_typography.dart';
import '../../../core/utils/custom_snackbar.dart';
import '../../auth/providers/auth_state_provider.dart';
import '../../common/widgets/clever/clever_button.dart';
import '../../common/widgets/clever/clever_sheet.dart';
import 'package:flutter_micro_interactions/flutter_micro_interactions.dart';
import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;

class EmailVerificationBottomSheet extends ConsumerStatefulWidget {
  final String? title;
  final String? description;
  final Widget? extensionContent;
  final FutureOr<void> Function()? onVerified;
  final String? primaryButtonLabel;
  final bool showEmailHelpers;
  final bool requireEmailVerification;
  final bool showVerifiedSnackbar;

  const EmailVerificationBottomSheet({
    super.key,
    this.title,
    this.description,
    this.extensionContent,
    this.onVerified,
    this.primaryButtonLabel,
    this.showEmailHelpers = true,
    this.requireEmailVerification = true,
    this.showVerifiedSnackbar = true,
  });

  static Future<void> show(
    BuildContext context, {
    String? title,
    String? description,
    Widget? extensionContent,
    FutureOr<void> Function()? onVerified,
    String? primaryButtonLabel,
    bool showEmailHelpers = true,
    bool requireEmailVerification = true,
    bool showVerifiedSnackbar = true,
  }) {
    return showModalBottomSheet(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: CleverColors.bgCanvas,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(CleverRadius.sheet),
        ),
      ),
      builder: (context) => EmailVerificationBottomSheet(
        title: title,
        description: description,
        extensionContent: extensionContent,
        onVerified: onVerified,
        primaryButtonLabel: primaryButtonLabel,
        showEmailHelpers: showEmailHelpers,
        requireEmailVerification: requireEmailVerification,
        showVerifiedSnackbar: showVerifiedSnackbar,
      ),
    );
  }

  @override
  ConsumerState<EmailVerificationBottomSheet> createState() =>
      _EmailVerificationBottomSheetState();
}

class _EmailVerificationBottomSheetState
    extends ConsumerState<EmailVerificationBottomSheet> {
  bool _isChecking = false;
  bool _isResending = false;

  Future<void> _checkStatus() async {
    setState(() => _isChecking = true);

    try {
      if (!widget.requireEmailVerification) {
        try {
          await widget.onVerified?.call();
        } catch (_) {
          // Caller surfaced its own error; keep the sheet open so the user can retry.
          return;
        }
        if (mounted) {
          Navigator.pop(context);
        }
        return;
      }

      await ref.read(authRepositoryProvider).reloadUser();
      final user = fb.FirebaseAuth.instance.currentUser;

      if (user?.emailVerified ?? false) {
        // Force-refresh the Firebase ID token so its email_verified claim
        // matches the updated FirebaseAuth state. The backend checks this
        // claim on every request — without a refresh the old token (stale
        // for ~1h) would keep returning 403 EMAIL_NOT_VERIFIED.
        await user!.getIdToken(true);

        if (mounted) {
          Navigator.pop(context);
          if (widget.showVerifiedSnackbar) {
            CustomSnackBar.showSuccess(
              context,
              AppLocalizations.of(context)!.emailVerifiedSuccess,
            );
          }
          await widget.onVerified?.call();
        }
      } else {
        if (mounted) {
          CustomSnackBar.showWarning(
            context,
            AppLocalizations.of(context)!.emailNotVerifiedYet,
          );
        }
      }
    } catch (e) {
      if (mounted) {
        CustomSnackBar.showError(context, e.toString());
      }
    } finally {
      if (mounted) {
        setState(() => _isChecking = false);
      }
    }
  }

  Future<void> _resendLink() async {
    setState(() => _isResending = true);
    try {
      await ref.read(authRepositoryProvider).sendEmailVerification();
      if (mounted) {
        CustomSnackBar.showSuccess(
          context,
          AppLocalizations.of(context)!.verificationEmailSent,
        );
      }
    } catch (e) {
      if (mounted) {
        CustomSnackBar.showError(context, e.toString());
      }
    } finally {
      if (mounted) {
        setState(() => _isResending = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    fb.User? user;
    try {
      user = fb.FirebaseAuth.instance.currentUser;
    } catch (_) {}
    final email = user?.email ?? '';
    final l10n = AppLocalizations.of(context)!;

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.88,
      ),
      child: Container(
        decoration: const BoxDecoration(
          color: CleverColors.bgCanvas,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(CleverRadius.sheet),
          ),
        ),
        padding: EdgeInsets.fromLTRB(
          31,
          16,
          33,
          MediaQuery.of(context).padding.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const CleverSheetHeader(),
            const SizedBox(height: CleverSpacing.space16),
            Flexible(
              child: FadingScrollArea(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      widget.title ?? l10n.verifyYourEmail,
                      textAlign: TextAlign.center,
                      style: CleverTypography.h1.copyWith(
                        color: CleverColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: CleverSpacing.space12),
                    Text(
                      widget.description ?? l10n.verificationSentTo(email),
                      textAlign: TextAlign.center,
                      style: CleverTypography.body.copyWith(
                        color: CleverColors.textSecondary,
                      ),
                    ),
                    if (widget.extensionContent != null) ...[
                      const SizedBox(height: CleverSpacing.space24),
                      widget.extensionContent!,
                    ],
                    if (widget.showEmailHelpers) ...[
                      const SizedBox(height: CleverSpacing.space24),
                      Container(
                        padding: const EdgeInsets.all(CleverSpacing.space16),
                        decoration: BoxDecoration(
                          color: CleverColors.surfaceSelected,
                          borderRadius: BorderRadius.circular(CleverRadius.card),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.info_outline_rounded,
                              color: CleverColors.textSecondary,
                              size: 20,
                            ),
                            const SizedBox(width: CleverSpacing.space16),
                            Expanded(
                              child: Text(
                                l10n.checkSpamFolder,
                                style: CleverTypography.bodySm.copyWith(
                                  color: CleverColors.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: CleverSpacing.space24),
            CleverButton(
              label: widget.primaryButtonLabel ?? l10n.iHaveVerified,
              onTap: _isChecking ? null : _checkStatus,
              busy: _isChecking,
            ),
            if (widget.showEmailHelpers) ...[
              const SizedBox(height: CleverSpacing.space16),
              if (_isChecking)
                SizedBox(
                  height: 20,
                  child: TypewriterText(
                    strings: [
                      l10n.checkingSystem,
                      l10n.validatingLink,
                      l10n.almostThere,
                    ],
                    style: CleverTypography.bodyStrong.copyWith(
                      color: CleverColors.textSecondary,
                    ),
                    pauseBetween: const Duration(milliseconds: 800),
                  ),
                )
              else
                TextButton(
                  onPressed: _isResending ? null : _resendLink,
                  child: Text(
                    _isResending ? l10n.sending : l10n.resendEmail,
                    style: CleverTypography.bodyStrong.copyWith(
                      color: CleverColors.textLink,
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
