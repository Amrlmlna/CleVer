import 'dart:async';

import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_micro_interactions/flutter_micro_interactions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/services/payment_service.dart';
import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_dimensions.dart';
import '../../../core/theme/clever/clever_typography.dart';
import '../../../core/utils/subscription_formatter.dart';
import '../../auth/utils/auth_guard.dart';
import '../../common/widgets/clever/clever_button.dart';
import '../../common/widgets/clever/clever_loading_screen.dart';
import '../../common/widgets/clever/clever_offline_screen.dart';
import '../../common/widgets/clever_page_header.dart';
import '../../paywall/models/paywall_models.dart';
import '../../paywall/widgets/paywall_visuals.dart';
import '../providers/template_provider.dart';
import '../providers/template_selection_controller.dart';
import 'template_grid_item.dart';

class StyleSelectionContent extends ConsumerWidget {
  final VoidCallback onExport;

  const StyleSelectionContent({super.key, required this.onExport});

  Future<void> _openPaywall(
    BuildContext context,
    WidgetRef ref, {
    String? templateId,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    if (!AuthGuard.check(
      context,
      featureTitle: l10n.authWallBuyCredits,
      featureDescription: l10n.authWallBuyCreditsDesc,
    )) {
      return;
    }

    final purchased = await PaymentService.presentPaywall(
      context,
      source: PaywallSource.templateLocked,
      templateId: templateId,
    );
    if (purchased) {
      ref.invalidate(templatesProvider);
      ref.invalidate(templateSelectionControllerProvider);
      if (templateId != null) {
        ref
            .read(templateSelectionControllerProvider.notifier)
            .selectStyle(templateId);
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(templateSelectionControllerProvider);
    final l10n = AppLocalizations.of(context)!;

    if (state.isLoading) {
      return CleverLoadingScreen(
        showBatal: false,
        messages: [
          l10n.fetchingTemplates,
          l10n.preparingGallery,
          l10n.loadingPreview,
        ],
      );
    }

    if (state.errorMessage != null) {
      return CleverOfflineScreen(
        title: state.errorMessage!,
        message: l10n.errorRetryHint,
        onRetry: () => ref.invalidate(templatesProvider),
      );
    }

    final templates = state.templates;
    final selectedStyleId = state.selectedStyleId;
    final isSubscribed = templates.any((t) => t.isSubscribed);
    final allLocked = templates.isNotEmpty && templates.every((t) => t.isLocked);
    final remainingFree = templates.isEmpty
        ? 0
        : (templates.first.maxFreeGenerations - templates.first.currentUsage)
              .clamp(0, templates.first.maxFreeGenerations);

    return Scaffold(
      backgroundColor: CleverColors.bgCanvas,
      body: Column(
        children: [
          CleverPageHeader(
            title: l10n.selectTemplate,
            showBack: true,
            trailing: templates.isEmpty
                ? null
                : _SubscriptionBadge(
                    isSubscribed: isSubscribed,
                    expiryDate: templates.first.subscriptionExpiry,
                    remainingFree: remainingFree,
                    allLocked: allLocked,
                    onTap: () => _openPaywall(context, ref),
                  ),
          ),
          if (allLocked)
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
              child: _LockedGalleryBanner(
                onTap: () => _openPaywall(context, ref),
              ),
            ),
          Expanded(
            child: GridView.builder(
              padding: EdgeInsets.fromLTRB(24, allLocked ? 16 : 24, 24, 8),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.7,
                crossAxisSpacing: 20,
                mainAxisSpacing: 24,
              ),
              itemCount: templates.length,
              itemBuilder: (context, index) {
                final template = templates[index];
                return TemplateGridItem(
                  template: template,
                  isSelected: template.id == selectedStyleId,
                  onTap: () {
                    if (template.isLocked) {
                      _openPaywall(context, ref, templateId: template.id);
                    } else {
                      ref
                          .read(templateSelectionControllerProvider.notifier)
                          .selectStyle(template.id);
                    }
                  },
                );
              },
            ),
          ),
          _BottomActionBar(
            allLocked: allLocked,
            previewLabel: l10n.previewTemplate,
            unlockLabel: l10n.templateUnlockAllCta,
            onPreview: onExport,
            onUnlock: () => _openPaywall(context, ref),
          ),
        ],
      ),
    );
  }
}

class _LockedGalleryBanner extends StatelessWidget {
  final VoidCallback onTap;

  const _LockedGalleryBanner({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return TapFeedback.scale(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          decoration: BoxDecoration(
            color: CleverColors.surfaceSelected,
            borderRadius: BorderRadius.circular(CleverRadius.card),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.templateLockedBannerTitle,
                      style: CleverTypography.labelWeight(
                        FontWeight.w600,
                      ).copyWith(color: CleverColors.textPrimary),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.templateLockedBannerSubtitle,
                      style: CleverTypography.caption.copyWith(
                        color: CleverColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: PaywallPalette.ctaEspresso,
                  borderRadius: BorderRadius.circular(CleverRadius.chip),
                ),
                child: Text(
                  l10n.templateUnlockProBadge,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    height: 16 / 12,
                    fontWeight: FontWeight.w600,
                    color: CleverColors.textOnDark,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SubscriptionBadge extends StatefulWidget {
  final bool isSubscribed;
  final DateTime? expiryDate;
  final int remainingFree;
  final bool allLocked;
  final VoidCallback onTap;

  const _SubscriptionBadge({
    required this.isSubscribed,
    this.expiryDate,
    required this.remainingFree,
    required this.allLocked,
    required this.onTap,
  });

  @override
  State<_SubscriptionBadge> createState() => _SubscriptionBadgeState();
}

class _SubscriptionBadgeState extends State<_SubscriptionBadge> {
  Timer? _timer;
  String _timeLeft = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _updateTimeLeft();
        _timer = Timer.periodic(const Duration(minutes: 1), (timer) {
          if (mounted) _updateTimeLeft();
        });
      }
    });
  }

  @override
  void didUpdateWidget(_SubscriptionBadge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.expiryDate != widget.expiryDate ||
        oldWidget.isSubscribed != widget.isSubscribed) {
      _updateTimeLeft();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _updateTimeLeft() {
    if (!widget.isSubscribed || widget.expiryDate == null) {
      if (mounted) setState(() => _timeLeft = '');
      return;
    }

    final l10n = AppLocalizations.of(context);
    if (l10n == null) return;

    final timeStr = SubscriptionFormatter.formatRemainingTime(
      widget.expiryDate!,
      l10n,
    );

    if (mounted) setState(() => _timeLeft = timeStr);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isLifetime =
        widget.isSubscribed &&
        widget.expiryDate != null &&
        widget.expiryDate!.difference(DateTime.now()).inDays > 365 * 10;

    if (widget.isSubscribed) {
      final label = isLifetime
          ? 'Pro · ∞'
          : (_timeLeft.isEmpty ? 'Pro' : 'Pro · $_timeLeft');
      return PaywallMintPill(label: label, dense: true);
    }

    return TapFeedback.scale(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: CleverColors.bgCanvas,
            borderRadius: BorderRadius.circular(CleverRadius.chip),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.allLocked) ...[
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: PaywallPalette.mintAccent,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
              ],
              Text(
                widget.allLocked
                    ? l10n.templateUnlockProBadge
                    : l10n.templateQuotaRemaining(widget.remainingFree),
                style: CleverTypography.microWeight(FontWeight.w600).copyWith(
                  color: CleverColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BottomActionBar extends StatelessWidget {
  final bool allLocked;
  final String previewLabel;
  final String unlockLabel;
  final VoidCallback onPreview;
  final VoidCallback onUnlock;

  const _BottomActionBar({
    required this.allLocked,
    required this.previewLabel,
    required this.unlockLabel,
    required this.onPreview,
    required this.onUnlock,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
        child: allLocked
            ? PaywallPrimaryCta(label: unlockLabel, onTap: onUnlock)
            : CleverButton(label: previewLabel, onTap: onPreview),
      ),
    );
  }
}
