import 'package:cached_network_image/cached_network_image.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_micro_interactions/flutter_micro_interactions.dart';
import 'package:go_router/go_router.dart';
import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:clever/core/utils/custom_snackbar.dart';

import '../../../core/providers/locale_provider.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/services/payment_service.dart';
import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_dimensions.dart';
import '../../../core/theme/clever/clever_typography.dart';
import '../../auth/providers/auth_state_provider.dart';
import '../../auth/utils/auth_guard.dart';
import '../../common/utils/account_actions.dart';
import '../../common/widgets/clever_page_header.dart';
import '../../common/widgets/tinted_asset_icon.dart';
import '../../paywall/models/paywall_models.dart';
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

  bool get _hasPasswordProvider {
    final user = FirebaseAuth.instance.currentUser;
    return user?.providerData.any((p) => p.providerId == 'password') ?? false;
  }

  Future<void> _syncData() async {
    if (_isSyncing) return;
    final user = ref.read(authStateProvider).value;
    if (user == null) return;

    setState(() => _isSyncing = true);
    try {
      await ref.read(profileSyncProvider).initialCloudFetch(user.uid);
    } finally {
      if (mounted) setState(() => _isSyncing = false);
    }
  }

  Future<void> _editDisplayName(String? currentName) async {
    final l10n = AppLocalizations.of(context)!;
    final controller = TextEditingController(text: currentName);

    final newName = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: CleverColors.textOnInverse,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(CleverRadius.sheet),
        ),
      ),
      builder: (context) => Padding(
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
            TextField(
              controller: controller,
              autofocus: true,
              style: CleverTypography.body.copyWith(
                color: CleverColors.textPrimary,
              ),
              decoration: InputDecoration(
                hintText: AppLocalizations.of(context)!.typeHere,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: CleverSpacing.space16),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, controller.text.trim()),
              child: Text(l10n.save),
            ),
          ],
        ),
      ),
    );

    if (newName == null || newName.isEmpty) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    await user.updateProfile(displayName: newName);
    await user.reload();
    if (!mounted) return;
    CustomSnackBar.showSuccess(
      context,
      AppLocalizations.of(context)!.profileEditNameSaved,
    );
  }

  Future<void> _sendPasswordReset() async {
    final l10n = AppLocalizations.of(context)!;
    final email = FirebaseAuth.instance.currentUser?.email;
    if (email == null) return;

    await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
    if (!mounted) return;
    CustomSnackBar.showSuccess(context, l10n.profilePasswordResetSent);
  }

  void _chooseLanguage() {
    final ref = this.ref;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: CleverColors.textOnInverse,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(CleverRadius.sheet),
        ),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('indonesia'),
              onTap: () {
                ref
                    .read(localeNotifierProvider.notifier)
                    .setLocale(const Locale('id'));
                Navigator.pop(context);
              },
            ),
            ListTile(
              title: const Text('english'),
              onTap: () {
                ref
                    .read(localeNotifierProvider.notifier)
                    .setLocale(const Locale('en'));
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final user = ref.watch(authStateProvider).value;
    final templatesAsync = ref.watch(templatesProvider);
    final templates = templatesAsync.value ?? const [];
    final isSubscribed = templates.any((t) => t.isSubscribed);
    final firstTemplate = templates.isNotEmpty ? templates.first : null;

    void openUpgradePaywall() {
      AuthGuard.protected(
        context,
        () async {
          final purchased = await PaymentService.presentPaywall(
            context,
            source: PaywallSource.wallet,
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

    Future<void> managePlan() async {
      final changed = await PaymentService.openSubscriptionManagement(context);
      if (changed) {
        ref.invalidate(templatesProvider);
        ref.invalidate(transactionHistoryProvider);
      }
    }

    return Scaffold(
      backgroundColor: CleverColors.bgCanvas,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CleverPageHeader(
              title: l10n.profileSettingsTitle,
              onClose: widget.onClose,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: CleverSpacing.space16,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: CleverSpacing.space24),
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
                      style: CleverTypography.bodyStrong.copyWith(
                        color: CleverColors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(height: CleverSpacing.space12),
                  SubscriptionMembershipCard(
                    isLoading:
                        templatesAsync.isLoading && !templatesAsync.hasValue,
                    isSubscribed: isSubscribed,
                    subscriptionExpiry: firstTemplate?.subscriptionExpiry,
                    subscriptionType: firstTemplate?.subscriptionType,
                    usedFreeExports: firstTemplate?.currentUsage ?? 0,
                    maxFreeExports: firstTemplate?.maxFreeGenerations ?? 2,
                    onUpgrade: openUpgradePaywall,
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
                        onTap: _chooseLanguage,
                        trailing: Opacity(
                          opacity: 0.62,
                          child: Text(
                            l10n.profileLanguageName,
                            style: CleverTypography.body.copyWith(
                              color: CleverColors.textPrimary,
                            ),
                          ),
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
                        onTap: () async {
                          await ref.read(authRepositoryProvider).signOut();
                        },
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
                  const SizedBox(height: 120),
                ],
              ),
            ),
          ],
        ),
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
                    style: CleverTypography.body.copyWith(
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
