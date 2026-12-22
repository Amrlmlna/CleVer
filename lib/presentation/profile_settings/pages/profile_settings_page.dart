import 'package:cached_network_image/cached_network_image.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_micro_interactions/flutter_micro_interactions.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:clever/core/utils/custom_snackbar.dart';

import '../../../core/providers/feedback_provider.dart';
import '../../../core/providers/locale_provider.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/services/feedback_service.dart';
import '../../../core/services/payment_service.dart';
import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_dimensions.dart';
import '../../../core/theme/clever/clever_motion.dart';
import '../../../core/theme/clever/clever_typography.dart';
import '../../auth/providers/auth_state_provider.dart';
import '../../auth/utils/auth_guard.dart';
import '../../common/utils/account_actions.dart';
import '../../common/widgets/clever/clever_button.dart';
import '../../common/widgets/clever/clever_text_field.dart';
import '../../common/widgets/clever_page_scaffold.dart';
import '../../common/widgets/tinted_asset_icon.dart';
import '../../drafts/providers/completed_cv_sync_provider.dart';
import '../../drafts/providers/draft_sync_provider.dart';
import '../../cover_letter/providers/cover_letter_provider.dart';
import '../../paywall/models/paywall_models.dart';
import '../../paywall/providers/promo_spin_provider.dart';
import '../../profile/providers/profile_sync_provider.dart';
import '../../templates/providers/template_provider.dart';
import '../../wallet/providers/transaction_provider.dart';
import '../widgets/profile_section_card.dart';
import '../widgets/subscription_membership_card.dart';

/// Profile Settings (Figma ProfilePage 714:1383 & Subscription 822:1233):
/// account identity, membership card → Transaction History, security,
/// preferences (language, sync), help, and session management. Opened via
/// the header avatar's container-transform morph — [onClose] collapses back.
class ProfileSettingsPage extends ConsumerStatefulWidget {
  final VoidCallback onClose;

  const ProfileSettingsPage({super.key, required this.onClose});

  @override
  ConsumerState<ProfileSettingsPage> createState() =>
      _ProfileSettingsPageState();
}

class _ProfileSettingsPageState extends ConsumerState<ProfileSettingsPage> {
  bool _isSyncing = false;
  bool _isSendingPasswordReset = false;

  bool get _hasPasswordProvider {
    try {
      final user = FirebaseAuth.instance.currentUser;
      return user?.providerData.any((p) => p.providerId == 'password') ??
          false;
    } catch (_) {
      return false;
    }
  }

  Future<void> _syncData() async {
    if (_isSyncing) return;
    final user = ref.read(authStateProvider).value;
    if (user == null) return;

    final l10n = AppLocalizations.of(context)!;
    setState(() => _isSyncing = true);
    try {
      await ref.read(profileSyncProvider).syncProfileNow();
      final results = await Future.wait([
        ref.read(profileSyncProvider).initialCloudFetch(user.uid),
        ref.read(draftSyncProvider).initialCloudFetch(user.uid),
        ref.read(completedCVSyncProvider).initialCloudFetch(user.uid),
        ref.read(coverLetterSyncProvider).initialCloudFetch(user.uid),
      ]);
      ref.invalidate(templatesProvider);
      if (!mounted) return;
      if (results.every((ok) => ok)) {
        CustomSnackBar.showSuccess(
          context,
          l10n.profileSavedTitle,
          description: l10n.profileSavedDesc,
        );
      } else {
        CustomSnackBar.showError(context, l10n.errorGeneric);
      }
    } catch (_) {
      if (mounted) {
        CustomSnackBar.showError(context, l10n.errorGeneric);
      }
    } finally {
      if (mounted) setState(() => _isSyncing = false);
    }
  }

  Future<void> _editDisplayName(String? currentName) async {
    final newName = await showModalBottomSheet<String>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: CleverColors.textOnInverse,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(CleverRadius.sheet),
        ),
      ),
      builder: (context) => _EditDisplayNameSheet(initialName: currentName),
    );

    if (newName == null || newName.isEmpty || !mounted) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    try {
      await user.updateDisplayName(newName);
      await user.reload();
      if (!mounted) return;
      CustomSnackBar.showSuccess(
        context,
        AppLocalizations.of(context)!.profileEditNameSaved,
      );
    } catch (_) {
      if (!mounted) return;
      CustomSnackBar.showError(
        context,
        AppLocalizations.of(context)!.errorGeneric,
      );
    }
  }

  Future<void> _sendPasswordReset() async {
    if (_isSendingPasswordReset) return;
    final l10n = AppLocalizations.of(context)!;
    final email = FirebaseAuth.instance.currentUser?.email;
    if (email == null) return;

    setState(() => _isSendingPasswordReset = true);
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      if (!mounted) return;
      CustomSnackBar.showSuccess(context, l10n.profilePasswordResetSent);
    } catch (_) {
      if (!mounted) return;
      CustomSnackBar.showError(context, l10n.errorGeneric);
    } finally {
      if (mounted) setState(() => _isSendingPasswordReset = false);
    }
  }

  void _setLanguage(Locale locale) {
    if (ref.read(localeNotifierProvider).languageCode == locale.languageCode) {
      return;
    }
    CleverFeedback.selection();
    ref.read(localeNotifierProvider.notifier).setLocale(locale);
  }

  void _setSoundEffects(bool enabled) {
    CleverFeedback.selection();
    ref.read(soundEffectsProvider.notifier).setEnabled(enabled);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final user = ref.watch(authStateProvider).value;
    final currentLocale = ref.watch(localeNotifierProvider);
    final soundEnabled = ref.watch(soundEffectsProvider);
    final isIndonesian = currentLocale.languageCode == 'id';
    final templatesAsync = ref.watch(templatesProvider);
    final templates = templatesAsync.value ?? const [];
    final isSubscribed = templates.any((t) => t.isSubscribed);
    final firstTemplate = templates.isNotEmpty ? templates.first : null;

    void openUpgradePaywall({bool openSpinImmediately = false}) {
      AuthGuard.protected(
        context,
        () async {
          final purchased = await PaymentService.presentPaywall(
            context,
            source: PaywallSource.wallet,
            openSpinImmediately: openSpinImmediately,
          );
          if (purchased) {
            ref.invalidate(templatesProvider);
            ref.invalidate(transactionHistoryProvider);
          }
        },
        featureTitle: l10n.authWallBuyCredits,
        featureDescription: l10n.authWallBuyCreditsDesc,
      )();
    }

    final promoSpin = ref.watch(promoSpinProvider).valueOrNull;

    Future<void> managePlan() async {
      final changed = await PaymentService.openSubscriptionManagement(context);
      if (changed) {
        ref.invalidate(templatesProvider);
        ref.invalidate(transactionHistoryProvider);
      }
    }

    return CleverPageScaffold(
      title: l10n.profileSettingsTitle,
      titleStyle: CleverTypography.h3,
      onClose: widget.onClose,
      scrollable: true,
      contentPadding: const EdgeInsets.fromLTRB(
        CleverSpacing.space16,
        CleverSpacing.space24,
        CleverSpacing.space16,
        CleverSpacing.space16,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _AccountCard(
            name: user?.displayName,
            email: user?.email ?? '',
            photoUrl: user?.photoUrl,
            onEdit: () => _editDisplayName(user?.displayName),
          ),
          const SizedBox(height: CleverSpacing.space24),
          Opacity(
            opacity: 0.62,
            child: Text(
              l10n.profileSectionSubscription,
              style: CleverTypography.label.copyWith(
                color: CleverColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: CleverSpacing.space12),
          SubscriptionMembershipCard(
            isLoading:
                templatesAsync.isLoading && !templatesAsync.hasValue,
            hasError:
                templatesAsync.hasError && !templatesAsync.hasValue,
            onRetry: () => ref.invalidate(templatesProvider),
            isSubscribed: isSubscribed,
            subscriptionExpiry: firstTemplate?.subscriptionExpiry,
            subscriptionType: firstTemplate?.subscriptionType,
            usedFreeExports: firstTemplate?.currentUsage ?? 0,
            maxFreeExports: firstTemplate?.maxFreeGenerations ?? 2,
            promoSpin: promoSpin,
            onUpgrade: () => openUpgradePaywall(),
            onSpin: () => openUpgradePaywall(openSpinImmediately: true),
            onManagePlan: managePlan,
            onOpenHistory: () =>
                context.push(AppRoutes.transactionHistory),
          ),
          if (_hasPasswordProvider) ...[
            const SizedBox(height: CleverSpacing.space24),
            ProfileSectionCard(
              heading: l10n.profileSectionSecurity,
              rows: [
                ProfileRow(
                  iconAsset: 'assets/images/home/ic_password.png',
                  label: l10n.profileRowPassword,
                  onTap: _sendPasswordReset,
                  showDivider: false,
                ),
              ],
            ),
          ],
          const SizedBox(height: CleverSpacing.space24),
          ProfileSectionCard(
            heading: l10n.profileSectionPreferences,
            rows: [
              ProfileRow(
                iconAsset: 'assets/images/home/ic_globe.png',
                label: l10n.profileRowLanguage,
                onTap: () => _setLanguage(
                  isIndonesian
                      ? const Locale('en')
                      : const Locale('id'),
                ),
                trailing: _LanguageSegmentedToggle(
                  isIndonesian: isIndonesian,
                  onSelect: _setLanguage,
                ),
              ),
              ProfileRow(
                icon: soundEnabled
                    ? Icons.volume_up_rounded
                    : Icons.volume_off_rounded,
                label: l10n.profileRowSoundEffects,
                onTap: () => _setSoundEffects(!soundEnabled),
                trailing: _SoundEffectsToggle(
                  enabled: soundEnabled,
                  onToggle: _setSoundEffects,
                ),
              ),
              ProfileRow(
                iconAsset: 'assets/images/home/ic_data.png',
                label: l10n.syncData,
                onTap: _syncData,
                showDivider: false,
                trailing: AnimatedRotation(
                  turns: _isSyncing ? 1 : 0,
                  duration: const Duration(milliseconds: 800),
                  child: TintedAssetIcon(
                    asset: 'assets/images/home/ic_refresh.png',
                    color: CleverColors.textPrimary,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: CleverSpacing.space24),
          ProfileSectionCard(
            heading: l10n.profileSectionHelp,
            rows: [
              ProfileRow(
                iconAsset: 'assets/images/home/ic_help.png',
                label: l10n.profileRowFeedback,
                onTap: () => context.push(AppRoutes.feedback),
              ),
              ProfileRow(
                iconAsset: 'assets/images/home/ic_help_filled.png',
                label: l10n.profileRowHelpCenter,
                onTap: () => context.push(AppRoutes.help),
              ),
              ProfileRow(
                iconAsset: 'assets/images/home/ic_file_shield.png',
                label: l10n.profileRowTermsPrivacy,
                onTap: () => context.push(AppRoutes.legal),
                showDivider: false,
              ),
            ],
          ),
          const SizedBox(height: CleverSpacing.space24),
          ProfileSectionCard(
            heading: l10n.profileSectionOthers,
            rows: [
              ProfileRow(
                iconAsset: 'assets/images/home/ic_logout.png',
                label: l10n.logOut,
                onTap: () => AccountActions.confirmAndSignOut(context, ref),
              ),
              ProfileRow(
                iconAsset: 'assets/images/home/ic_trash.png',
                label: l10n.deleteAccount,
                iconColor: CleverColors.bgDanger,
                onTap: () =>
                    AccountActions.showDeleteAccountFlow(context, ref),
                showDivider: false,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AccountCard extends StatelessWidget {
  final String? name;
  final String email;
  final String? photoUrl;
  final VoidCallback onEdit;

  const _AccountCard({
    required this.name,
    required this.email,
    required this.photoUrl,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 13,
      ),
      decoration: BoxDecoration(
        color: CleverColors.surfaceSelected,
        borderRadius: BorderRadius.circular(CleverRadius.card),
      ),
      child: Row(
        children: [
          ClipOval(
            child: SizedBox(
              width: 77,
              height: 77,
              child: (photoUrl != null && photoUrl!.isNotEmpty)
                  ? CachedNetworkImage(
                      imageUrl: photoUrl!,
                      fit: BoxFit.cover,
                      placeholder: (_, __) => _fallbackAvatar(),
                      errorWidget: (_, __, ___) => _fallbackAvatar(),
                    )
                  : _fallbackAvatar(),
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  (name != null && name!.isNotEmpty) ? name! : l10n.untitled,
                  style: CleverTypography.h4.copyWith(
                    fontSize: 18,
                    height: 24 / 18,
                    color: CleverColors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Opacity(
                  opacity: 0.62,
                  child: Text(
                    email,
                    style: CleverTypography.bodySm.copyWith(
                      color: CleverColors.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          TapFeedback.scale(
            child: GestureDetector(
              onTap: onEdit,
              child: const TintedAssetIcon(
                asset: 'assets/images/home/ic_edit_pencil.png',
                color: CleverColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _fallbackAvatar() => Image.asset(
        'assets/images/home/avatar_fallback.png',
        fit: BoxFit.cover,
      );
}

class _SoundEffectsToggle extends StatelessWidget {
  final bool enabled;
  final ValueChanged<bool> onToggle;

  const _SoundEffectsToggle({
    required this.enabled,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onToggle(!enabled),
      child: AnimatedContainer(
        duration: CleverMotion.fast,
        curve: CleverMotion.easeOut,
        width: 52,
        height: 30,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: enabled
              ? CleverColors.surfaceInverse
              : CleverColors.bgCanvas,
          borderRadius: BorderRadius.circular(CleverRadius.chip),
          border: Border.all(
            color: enabled
                ? CleverColors.surfaceInverse
                : CleverColors.borderSubtle.withValues(alpha: 0.7),
            width: 1,
          ),
        ),
        child: AnimatedAlign(
          duration: CleverMotion.fast,
          curve: CleverMotion.easeOut,
          alignment: enabled ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              color: enabled
                  ? CleverColors.textOnInverse
                  : CleverColors.textSecondary,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
    );
  }
}

class _LanguageSegmentedToggle extends StatelessWidget {
  final bool isIndonesian;
  final ValueChanged<Locale> onSelect;

  const _LanguageSegmentedToggle({
    required this.isIndonesian,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 92,
      height: 32,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: CleverColors.bgCanvas,
        borderRadius: BorderRadius.circular(CleverRadius.chip),
        border: Border.all(
          color: CleverColors.borderSubtle.withValues(alpha: 0.5),
          width: 1,
        ),
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            alignment: isIndonesian
                ? Alignment.centerLeft
                : Alignment.centerRight,
            duration: CleverMotion.transition,
            curve: CleverMotion.transitionCurve,
            child: FractionallySizedBox(
              widthFactor: 0.5,
              heightFactor: 1.0,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: CleverColors.surfaceInverse,
                  borderRadius: BorderRadius.circular(CleverRadius.chip),
                ),
              ),
            ),
          ),
          Row(
            children: [
              _SegmentOption(
                label: 'ID',
                selected: isIndonesian,
                onTap: () => onSelect(const Locale('id')),
              ),
              _SegmentOption(
                label: 'EN',
                selected: !isIndonesian,
                onTap: () => onSelect(const Locale('en')),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SegmentOption extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SegmentOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Center(
          child: AnimatedDefaultTextStyle(
            duration: CleverMotion.transition,
            curve: CleverMotion.transitionCurve,
            style: GoogleFonts.inter(
              fontSize: 12,
              height: 16 / 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.4,
              color: selected
                  ? CleverColors.textOnInverse
                  : CleverColors.textSecondary,
            ),
            child: Text(label),
          ),
        ),
      ),
    );
  }
}

class _EditDisplayNameSheet extends StatefulWidget {
  final String? initialName;

  const _EditDisplayNameSheet({this.initialName});

  @override
  State<_EditDisplayNameSheet> createState() => _EditDisplayNameSheetState();
}

class _EditDisplayNameSheetState extends State<_EditDisplayNameSheet> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: EdgeInsets.only(
        left: CleverSpacing.space24,
        right: CleverSpacing.space24,
        top: CleverSpacing.space24,
        bottom: MediaQuery.of(context).viewInsets.bottom +
            CleverSpacing.space24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.profileEditNameTitle,
            style: CleverTypography.h3.copyWith(
              color: CleverColors.textPrimary,
            ),
          ),
          const SizedBox(height: CleverSpacing.space16),
          CleverTextField(
            controller: _controller,
            hintText: l10n.typeHere,
            surface: CleverFieldSurface.outline,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => Navigator.pop(context, _controller.text.trim()),
          ),
          const SizedBox(height: CleverSpacing.space16),
          CleverButton(
            label: l10n.save,
            onTap: () => Navigator.pop(context, _controller.text.trim()),
          ),
        ],
      ),
    );
  }
}
