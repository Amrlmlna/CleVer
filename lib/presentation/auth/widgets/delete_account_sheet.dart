import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter/material.dart';
import 'package:clever/l10n/generated/app_localizations.dart';

import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_dimensions.dart';
import '../../../core/theme/clever/clever_typography.dart';
import '../../common/widgets/clever/clever_button.dart';
import '../../common/widgets/clever/clever_google_button.dart';
import '../../common/widgets/clever/clever_sheet.dart';
import '../../common/widgets/clever/clever_text_field.dart';

enum DeleteAccountAuthMethod { password, google, other }

typedef DeleteAccountConfirmCallback =
    Future<void> Function({
      required bool confirmSubscriptionLoss,
      required bool keepLocalData,
    });

/// Dedicated 2-step destructive bottom sheet for permanent account deletion.
///
/// Step 1 surfaces permanent data impact, store billing cancellation warning
/// (with direct store management shortcut + explicit acknowledgement checkbox),
/// and local-data retention toggle.
///
/// Step 2 enforces identity proof (password or interactive Google re-auth)
/// plus a typed confirmation keyword before calling the destructive endpoint.
class DeleteAccountSheet extends StatefulWidget {
  const DeleteAccountSheet({
    super.key,
    required this.isSubscribed,
    required this.onConfirmDelete,
    this.authMethod,
    this.userEmail,
    this.onManageSubscription,
    this.onReauthenticatePassword,
    this.onReauthenticateGoogle,
  });

  final bool isSubscribed;
  final DeleteAccountAuthMethod? authMethod;
  final String? userEmail;
  final VoidCallback? onManageSubscription;
  final Future<void> Function(String password)? onReauthenticatePassword;
  final Future<void> Function()? onReauthenticateGoogle;
  final DeleteAccountConfirmCallback onConfirmDelete;

  static Future<void> show(
    BuildContext context, {
    required bool isSubscribed,
    required DeleteAccountConfirmCallback onConfirmDelete,
    DeleteAccountAuthMethod? authMethod,
    String? userEmail,
    VoidCallback? onManageSubscription,
    Future<void> Function(String password)? onReauthenticatePassword,
    Future<void> Function()? onReauthenticateGoogle,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: CleverColors.bgCanvas,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(CleverRadius.sheet),
        ),
      ),
      builder: (_) => DeleteAccountSheet(
        isSubscribed: isSubscribed,
        authMethod: authMethod,
        userEmail: userEmail,
        onManageSubscription: onManageSubscription,
        onReauthenticatePassword: onReauthenticatePassword,
        onReauthenticateGoogle: onReauthenticateGoogle,
        onConfirmDelete: onConfirmDelete,
      ),
    );
  }

  @override
  State<DeleteAccountSheet> createState() => _DeleteAccountSheetState();
}

class _DeleteAccountSheetState extends State<DeleteAccountSheet> {
  int _step = 0;
  bool _keepLocalData = false;
  bool _ackSubscriptionLoss = false;
  bool _googleReauthenticated = false;
  bool _isVerifyingGoogle = false;
  bool _isDeleting = false;
  String? _errorMessage;

  final _passwordController = TextEditingController();
  final _keywordController = TextEditingController();

  late final DeleteAccountAuthMethod _authMethod = _resolveAuthMethod();
  late final String _userEmail = _resolveUserEmail();

  DeleteAccountAuthMethod _resolveAuthMethod() {
    if (widget.authMethod != null) return widget.authMethod!;
    try {
      final providers =
          fb.FirebaseAuth.instance.currentUser?.providerData ?? const [];
      if (providers.any((p) => p.providerId == 'password')) {
        return DeleteAccountAuthMethod.password;
      }
      if (providers.any((p) => p.providerId == 'google.com')) {
        return DeleteAccountAuthMethod.google;
      }
    } catch (_) {}
    return DeleteAccountAuthMethod.other;
  }

  String _resolveUserEmail() {
    if (widget.userEmail != null) return widget.userEmail!;
    try {
      return fb.FirebaseAuth.instance.currentUser?.email ?? '';
    } catch (_) {
      return '';
    }
  }

  @override
  void initState() {
    super.initState();
    _passwordController.addListener(_onInputChanged);
    _keywordController.addListener(_onInputChanged);
  }

  @override
  void dispose() {
    _passwordController.removeListener(_onInputChanged);
    _keywordController.removeListener(_onInputChanged);
    _passwordController.dispose();
    _keywordController.dispose();
    super.dispose();
  }

  void _onInputChanged() {
    if (mounted) setState(() {});
  }

  bool _canSubmitDelete(AppLocalizations l10n) {
    if (_isDeleting || _isVerifyingGoogle) return false;
    final keywordMatch =
        _keywordController.text.trim().toUpperCase() ==
        l10n.deleteAccountConfirmKeyword.toUpperCase();
    if (!keywordMatch) return false;

    return switch (_authMethod) {
      DeleteAccountAuthMethod.password => _passwordController.text.isNotEmpty,
      DeleteAccountAuthMethod.google => _googleReauthenticated,
      DeleteAccountAuthMethod.other => true,
    };
  }

  Future<void> _verifyGoogle() async {
    if (_isVerifyingGoogle || _isDeleting) return;
    setState(() {
      _isVerifyingGoogle = true;
      _errorMessage = null;
    });
    try {
      await widget.onReauthenticateGoogle?.call();
      if (!mounted) return;
      setState(() {
        _googleReauthenticated = true;
        _isVerifyingGoogle = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isVerifyingGoogle = false;
        _errorMessage = e.toString();
      });
    }
  }

  Future<void> _handleDelete() async {
    if (_isDeleting) return;
    setState(() {
      _isDeleting = true;
      _errorMessage = null;
    });
    try {
      if (_authMethod == DeleteAccountAuthMethod.password) {
        await widget.onReauthenticatePassword?.call(_passwordController.text);
      }
      await widget.onConfirmDelete(
        confirmSubscriptionLoss: widget.isSubscribed && _ackSubscriptionLoss,
        keepLocalData: _keepLocalData,
      );
      if (mounted && Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isDeleting = false;
        _errorMessage = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final viewInsetsBottom = MediaQuery.viewInsetsOf(context).bottom;
    final safeBottom = MediaQuery.paddingOf(context).bottom;

    return PopScope(
      canPop: !_isDeleting,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.88,
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            24,
            16,
            24,
            viewInsetsBottom + safeBottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildHeader(l10n),
              const SizedBox(height: CleverSpacing.space16),
              Flexible(
                child: FadingScrollArea(
                  child: _step == 0
                      ? _buildStepOne(l10n)
                      : _buildStepTwo(l10n),
                ),
              ),
              const SizedBox(height: CleverSpacing.space24),
              if (_step == 0)
                CleverButton(
                  label: l10n.next,
                  onTap: (!widget.isSubscribed || _ackSubscriptionLoss)
                      ? () => setState(() {
                          _step = 1;
                          _errorMessage = null;
                        })
                      : null,
                )
              else
                CleverButton(
                  label: l10n.deleteAccountPermanently,
                  style: CleverButtonStyle.danger,
                  busy: _isDeleting,
                  onTap: _canSubmitDelete(l10n) ? _handleDelete : null,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(AppLocalizations l10n) {
    return SizedBox(
      height: 36,
      child: Stack(
        children: [
          const CleverSheetHandle(),
          if (_step == 1)
            Positioned(
              top: 0,
              left: 0,
              child: GestureDetector(
                onTap: _isDeleting
                    ? null
                    : () => setState(() {
                        _step = 0;
                        _errorMessage = null;
                      }),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: const BoxDecoration(
                    color: CleverColors.surfaceSelected,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.arrow_back_rounded,
                    size: 18,
                    color: _isDeleting
                        ? CleverColors.stateDisabled
                        : CleverColors.textPrimary,
                  ),
                ),
              ),
            ),
          Positioned(
            top: 0,
            right: 0,
            child: Semantics(
              button: true,
              label: l10n.close,
              child: GestureDetector(
                onTap: _isDeleting ? null : () => Navigator.of(context).pop(),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: const BoxDecoration(
                    color: CleverColors.surfaceSelected,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.close_rounded,
                    size: 18,
                    color: _isDeleting
                        ? CleverColors.stateDisabled
                        : CleverColors.textPrimary,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepOne(AppLocalizations l10n) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.deleteAccountQuestion,
          textAlign: TextAlign.center,
          style: CleverTypography.h1.copyWith(color: CleverColors.textPrimary),
        ),
        const SizedBox(height: CleverSpacing.space8),
        Text(
          l10n.deleteAccountWarning,
          textAlign: TextAlign.center,
          style: CleverTypography.body.copyWith(
            color: CleverColors.textSecondary,
          ),
        ),
        const SizedBox(height: CleverSpacing.space24),
        _buildImpactCard(l10n),
        const SizedBox(height: CleverSpacing.space12),
        _buildMembershipCard(l10n),
        if (widget.isSubscribed) ...[
          const SizedBox(height: CleverSpacing.space12),
          _buildSubscriptionBillingCard(l10n),
        ],
        const SizedBox(height: CleverSpacing.space12),
        _buildLocalDataToggle(l10n),
      ],
    );
  }

  Widget _buildImpactCard(AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.all(CleverSpacing.space16),
      decoration: BoxDecoration(
        color: CleverColors.surfaceSelected,
        borderRadius: BorderRadius.circular(CleverRadius.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.deleteAccountImpactTitle,
            style: CleverTypography.microWeight(FontWeight.w600).copyWith(
              color: CleverColors.textSecondary,
            ),
          ),
          const SizedBox(height: CleverSpacing.space12),
          _ImpactRow(label: l10n.deleteAccountImpactProfile),
          const SizedBox(height: CleverSpacing.space8),
          _ImpactRow(label: l10n.deleteAccountImpactDocuments),
          const SizedBox(height: CleverSpacing.space8),
          _ImpactRow(label: l10n.deleteAccountImpactTracker),
        ],
      ),
    );
  }

  Widget _buildMembershipCard(AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
      decoration: BoxDecoration(
        color: CleverColors.surfaceSelected,
        borderRadius: BorderRadius.circular(CleverRadius.card),
      ),
      child: Column(
        children: [
          Text(
            l10n.membershipStatus,
            style: CleverTypography.microWeight(FontWeight.w600).copyWith(
              color: CleverColors.textSecondary,
            ),
          ),
          const SizedBox(height: CleverSpacing.space4),
          Text(
            widget.isSubscribed ? l10n.activePass : l10n.free,
            style: CleverTypography.h3.copyWith(
              color: widget.isSubscribed
                  ? CleverColors.textSuccess
                  : CleverColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubscriptionBillingCard(AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.all(CleverSpacing.space16),
      decoration: BoxDecoration(
        color: CleverColors.surfaceSelected,
        borderRadius: BorderRadius.circular(CleverRadius.card),
        border: Border.all(
          color: CleverColors.textDanger.withValues(alpha: 0.35),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.warning_amber_rounded,
                color: CleverColors.textDanger,
                size: 20,
              ),
              const SizedBox(width: CleverSpacing.space12),
              Expanded(
                child: Text(
                  l10n.deleteAccountBillingWarning,
                  style: CleverTypography.bodySm.copyWith(
                    color: CleverColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: CleverSpacing.space12),
          CleverButton(
            label: l10n.deleteAccountManageSubscription,
            style: CleverButtonStyle.canvas,
            height: 44,
            onTap: widget.onManageSubscription,
          ),
          const SizedBox(height: CleverSpacing.space8),
          CheckboxListTile(
            value: _ackSubscriptionLoss,
            onChanged: (value) =>
                setState(() => _ackSubscriptionLoss = value ?? false),
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            activeColor: CleverColors.bgDanger,
            title: Text(
              l10n.deleteAccountAckSubscription,
              style: CleverTypography.bodySm.copyWith(
                color: CleverColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLocalDataToggle(AppLocalizations l10n) {
    return Container(
      decoration: BoxDecoration(
        color: CleverColors.surfaceSelected,
        borderRadius: BorderRadius.circular(CleverRadius.card),
      ),
      child: SwitchListTile(
        value: _keepLocalData,
        onChanged: (val) => setState(() => _keepLocalData = val),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        title: Text(
          l10n.keepLocalData,
          style: CleverTypography.bodyStrong.copyWith(
            color: CleverColors.textPrimary,
          ),
        ),
        subtitle: Text(
          _keepLocalData
              ? l10n.keepLocalDataOnSubtitle
              : l10n.keepLocalDataOffSubtitle,
          style: CleverTypography.caption.copyWith(
            color: CleverColors.textSecondary,
          ),
        ),
        activeThumbColor: CleverColors.bgCanvas,
        activeTrackColor: CleverColors.surfaceInverse,
      ),
    );
  }

  Widget _buildStepTwo(AppLocalizations l10n) {
    final keyword = l10n.deleteAccountConfirmKeyword;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.deleteAccountStep2Title,
          textAlign: TextAlign.center,
          style: CleverTypography.h2.copyWith(color: CleverColors.textPrimary),
        ),
        const SizedBox(height: CleverSpacing.space8),
        Text(
          l10n.deleteAccountStep2Description,
          textAlign: TextAlign.center,
          style: CleverTypography.body.copyWith(
            color: CleverColors.textSecondary,
          ),
        ),
        if (_userEmail.isNotEmpty) ...[
          const SizedBox(height: CleverSpacing.space12),
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: CleverColors.surfaceSelected,
                borderRadius: BorderRadius.circular(CleverRadius.chip),
              ),
              child: Text(
                _userEmail,
                style: CleverTypography.caption.copyWith(
                  color: CleverColors.textPrimary,
                ),
              ),
            ),
          ),
        ],
        if (_authMethod == DeleteAccountAuthMethod.password) ...[
          const SizedBox(height: CleverSpacing.space24),
          Text(
            l10n.deleteAccountPasswordPrompt,
            style: CleverTypography.bodyStrong.copyWith(
              color: CleverColors.textPrimary,
            ),
          ),
          const SizedBox(height: CleverSpacing.space8),
          CleverTextField(
            controller: _passwordController,
            hintText: l10n.password,
            obscureText: true,
            surface: CleverFieldSurface.inset,
            enabled: !_isDeleting,
            textInputAction: TextInputAction.next,
          ),
        ] else if (_authMethod == DeleteAccountAuthMethod.google) ...[
          const SizedBox(height: CleverSpacing.space24),
          if (_googleReauthenticated)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: CleverColors.surfaceSelected,
                borderRadius: BorderRadius.circular(CleverRadius.card),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.check_circle_rounded,
                    color: CleverColors.textSuccess,
                    size: 20,
                  ),
                  const SizedBox(width: CleverSpacing.space12),
                  Expanded(
                    child: Text(
                      l10n.deleteAccountGoogleVerified,
                      style: CleverTypography.bodyStrong.copyWith(
                        color: CleverColors.textSuccess,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else
            CleverGoogleButton(
              label: l10n.deleteAccountGooglePrompt,
              onTap: (_isVerifyingGoogle || _isDeleting) ? null : _verifyGoogle,
            ),
        ],
        const SizedBox(height: CleverSpacing.space24),
        Text(
          l10n.deleteAccountTypeKeywordLabel(keyword),
          style: CleverTypography.bodyStrong.copyWith(
            color: CleverColors.textPrimary,
          ),
        ),
        const SizedBox(height: CleverSpacing.space8),
        CleverTextField(
          controller: _keywordController,
          hintText: keyword,
          surface: CleverFieldSurface.inset,
          enabled: !_isDeleting,
          textInputAction: TextInputAction.done,
        ),
        if (_errorMessage != null) ...[
          const SizedBox(height: CleverSpacing.space16),
          Container(
            padding: const EdgeInsets.all(CleverSpacing.space12),
            decoration: BoxDecoration(
              color: CleverColors.surfaceSelected,
              borderRadius: BorderRadius.circular(CleverRadius.card),
              border: Border.all(
                color: CleverColors.textDanger.withValues(alpha: 0.35),
              ),
            ),
            child: Text(
              _errorMessage!,
              style: CleverTypography.bodySm.copyWith(
                color: CleverColors.textDanger,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _ImpactRow extends StatelessWidget {
  const _ImpactRow({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(
          Icons.remove_circle_outline_rounded,
          size: 16,
          color: CleverColors.textDanger,
        ),
        const SizedBox(width: CleverSpacing.space8),
        Expanded(
          child: Text(
            label,
            style: CleverTypography.bodySm.copyWith(
              color: CleverColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
