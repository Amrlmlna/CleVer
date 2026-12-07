import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_micro_interactions/flutter_micro_interactions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/payment_service.dart';
import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_dimensions.dart';
import '../../../core/theme/clever/clever_typography.dart';
import '../../../core/utils/custom_snackbar.dart';
import '../../auth/utils/auth_guard.dart';
import '../../common/widgets/clever/clever_button.dart';
import '../../common/widgets/clever_page_header.dart';
import '../../paywall/models/paywall_models.dart';
import '../../paywall/providers/paywall_controller.dart';
import '../../paywall/widgets/paywall_visuals.dart';
import '../../templates/providers/template_provider.dart';
import '../providers/transaction_provider.dart';
import '../utils/transaction_presenter.dart';

/// Normalized transaction history screen (Figma `822:1597` & `822:1598`).
class TransactionHistoryPage extends ConsumerStatefulWidget {
  const TransactionHistoryPage({super.key});

  @override
  ConsumerState<TransactionHistoryPage> createState() =>
      _TransactionHistoryPageState();
}

class _TransactionHistoryPageState
    extends ConsumerState<TransactionHistoryPage> {
  bool _isRestoring = false;

  Future<void> _refresh() async {
    ref.invalidate(templatesProvider);
    await ref.read(transactionHistoryProvider.notifier).refresh();
  }

  Future<void> _restorePurchases() async {
    if (_isRestoring) return;
    final l10n = AppLocalizations.of(context)!;
    setState(() => _isRestoring = true);
    try {
      final restored = await RevenueCatPaywallGateway().restorePurchases();
      if (!mounted) return;
      if (restored) {
        ref.invalidate(templatesProvider);
        ref.invalidate(transactionHistoryProvider);
        CustomSnackBar.showSuccess(context, l10n.paywallRestoreSuccess);
      } else {
        CustomSnackBar.showInfo(context, l10n.paywallRestoreEmpty);
      }
    } catch (_) {
      if (mounted) {
        CustomSnackBar.showError(context, l10n.paywallErrorGeneric);
      }
    } finally {
      if (mounted) setState(() => _isRestoring = false);
    }
  }

  Future<void> _explorePlans() async {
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
      source: PaywallSource.wallet,
    );
    if (purchased && mounted) {
      ref.invalidate(templatesProvider);
      ref.invalidate(transactionHistoryProvider);
    }
  }

  @override
  Widget build(BuildContext context) {
    final transactionAsync = ref.watch(transactionHistoryProvider);
    final l10n = AppLocalizations.of(context)!;
    final localeTag = Localizations.localeOf(context).toLanguageTag();

    return Scaffold(
      backgroundColor: CleverColors.bgCanvas,
      body: Column(
        children: [
          CleverPageHeader(
            title: l10n.transactionHistory,
            showBack: true,
            titleStyle: CleverTypography.h1.copyWith(
              fontSize: 26,
              height: 32 / 26,
              color: CleverColors.textOnInverse,
            ),
          ),
          Expanded(
            child: transactionAsync.when(
              data: (transactions) {
                if (transactions.isEmpty) {
                  return RefreshIndicator(
                    onRefresh: _refresh,
                    child: LayoutBuilder(
                      builder: (context, constraints) => SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _EmptyTransactionsBody(
                                onExplorePlans: _explorePlans,
                              ),
                              Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  CleverSpacing.space16,
                                  0,
                                  CleverSpacing.space16,
                                  CleverSpacing.space40,
                                ),
                                child: _TransparencyFooter(
                                  isRestoring: _isRestoring,
                                  onRestore: _restorePurchases,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }

                final groups = TransactionPresenter.groupByMonth(
                  transactions,
                  localeTag: localeTag,
                );

                return RefreshIndicator(
                  onRefresh: _refresh,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(
                      CleverSpacing.space16,
                      CleverSpacing.space24,
                      CleverSpacing.space16,
                      CleverSpacing.space40,
                    ),
                    children: [
                      for (var i = 0; i < groups.length; i++) ...[
                        _MonthTransactionGroupCard(
                          group: groups[i],
                          localeTag: localeTag,
                        ),
                        const SizedBox(height: 20),
                      ],
                      _TransparencyFooter(
                        isRestoring: _isRestoring,
                        onRestore: _restorePurchases,
                      ),
                    ],
                  ),
                );
              },
              loading: () => const Center(
                child: CupertinoActivityIndicator(
                  radius: 14,
                  color: CleverColors.textPrimary,
                ),
              ),
              error: (_, _) => RefreshIndicator(
                onRefresh: _refresh,
                child: LayoutBuilder(
                  builder: (context, constraints) => SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.all(CleverSpacing.space24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                l10n.failedToLoadTransactions,
                                textAlign: TextAlign.center,
                                style: CleverTypography.label.copyWith(
                                  color: CleverColors.textDanger,
                                ),
                              ),
                              const SizedBox(height: CleverSpacing.space16),
                              CleverButton(
                                label: l10n.retry,
                                onTap: _refresh,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MonthTransactionGroupCard extends StatelessWidget {
  final TransactionMonthGroup group;
  final String localeTag;

  const _MonthTransactionGroupCard({
    required this.group,
    required this.localeTag,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Opacity(
          opacity: 0.62,
          child: Text(
            group.label,
            style: CleverTypography.labelWeight(FontWeight.w600).copyWith(
              color: CleverColors.textPrimary,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          decoration: BoxDecoration(
            color: CleverColors.surfaceSelected,
            borderRadius: BorderRadius.circular(CleverRadius.card),
          ),
          child: Column(
            children: [
              for (var i = 0; i < group.transactions.length; i++) ...[
                _NormalizedTransactionRow(
                  presentation: TransactionPresenter.present(
                    group.transactions[i],
                    l10n,
                    localeTag: localeTag,
                  ),
                ),
                if (i < group.transactions.length - 1)
                  Container(
                    height: 1,
                    color: CleverColors.textPrimary.withValues(alpha: 0.1),
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _NormalizedTransactionRow extends StatelessWidget {
  final TransactionPresentation presentation;

  const _NormalizedTransactionRow({required this.presentation});

  @override
  Widget build(BuildContext context) {
    final (badgeBg, iconColor, iconData) = switch (presentation.visualState) {
      TransactionVisualState.active => (
        CleverColors.surfaceSuccess,
        CleverColors.textSuccess,
        Icons.check_rounded,
      ),
      TransactionVisualState.canceled => (
        CleverColors.surfaceField,
        CleverColors.textAccent,
        Icons.cancel_outlined,
      ),
      TransactionVisualState.expired => (
        CleverColors.bgCanvas,
        CleverColors.textSecondary,
        presentation.isDayPass
            ? Icons.bolt_rounded
            : Icons.history_toggle_off_rounded,
      ),
      TransactionVisualState.legacyExport => (
        CleverColors.bgCanvas,
        CleverColors.textSecondary,
        Icons.file_upload_outlined,
      ),
    };

    final (pillBg, pillTextColor, pillWeight) = switch (presentation.visualState) {
      TransactionVisualState.active => (
        PaywallPalette.mintAccent,
        CleverColors.textSuccess,
        FontWeight.w600,
      ),
      TransactionVisualState.canceled => (
        CleverColors.surfaceField,
        CleverColors.textAccent,
        FontWeight.w600,
      ),
      TransactionVisualState.expired || TransactionVisualState.legacyExport => (
        CleverColors.bgCanvas,
        CleverColors.textSecondary,
        FontWeight.w500,
      ),
    };

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: badgeBg,
              borderRadius: BorderRadius.circular(CleverRadius.icon),
            ),
            child: Icon(iconData, color: iconColor, size: 19),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  presentation.title,
                  style: CleverTypography.bodyStrong.copyWith(
                    fontSize: 15,
                    height: 20 / 15,
                    color: CleverColors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  presentation.subtitle,
                  style: CleverTypography.caption.copyWith(
                    color: CleverColors.textSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (presentation.activeUntilLine != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    presentation.activeUntilLine!,
                    style: CleverTypography.microWeight(FontWeight.w500).copyWith(
                      color: CleverColors.textSuccess,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: pillBg,
              borderRadius: BorderRadius.circular(CleverRadius.chip),
            ),
            child: Text(
              presentation.statusBadgeLabel,
              style: CleverTypography.microWeight(
                pillWeight,
              ).copyWith(color: pillTextColor),
            ),
          ),
        ],
      ),
    );
  }
}

class _TransparencyFooter extends StatelessWidget {
  final bool isRestoring;
  final VoidCallback onRestore;

  const _TransparencyFooter({
    required this.isRestoring,
    required this.onRestore,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      children: [
        Text(
          l10n.txFooterProcessedByStore,
          textAlign: TextAlign.center,
          style: CleverTypography.caption.copyWith(
            color: CleverColors.textSecondary,
          ),
        ),
        const SizedBox(height: 4),
        TapFeedback.scale(
          child: GestureDetector(
            onTap: isRestoring ? null : onRestore,
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: isRestoring
                  ? const CupertinoActivityIndicator(
                      radius: 8,
                      color: CleverColors.textLink,
                    )
                  : Text(
                      l10n.paywallRestore,
                      textAlign: TextAlign.center,
                      style: CleverTypography.caption.copyWith(
                        fontWeight: FontWeight.w600,
                        color: CleverColors.textLink,
                      ),
                    ),
            ),
          ),
        ),
      ],
    );
  }
}

class _EmptyTransactionsBody extends StatelessWidget {
  final VoidCallback onExplorePlans;

  const _EmptyTransactionsBody({required this.onExplorePlans});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 24, 32, 64),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 68,
            height: 68,
            decoration: const BoxDecoration(
              color: CleverColors.surfaceSelected,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.receipt_long_outlined,
              size: 28,
              color: CleverColors.textPrimary,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            l10n.txEmptyTitle,
            textAlign: TextAlign.center,
            style: CleverTypography.h4.copyWith(
              fontSize: 18,
              height: 24 / 18,
              color: CleverColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 270),
            child: Text(
              l10n.txEmptySubtitle,
              textAlign: TextAlign.center,
              style: CleverTypography.labelWeight(
                FontWeight.w400,
              ).copyWith(color: CleverColors.textSecondary),
            ),
          ),
          const SizedBox(height: 16),
          TapFeedback.scale(
            child: GestureDetector(
              onTap: onExplorePlans,
              behavior: HitTestBehavior.opaque,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: PaywallPalette.ctaEspresso,
                  borderRadius: BorderRadius.circular(CleverRadius.chip),
                ),
                child: Text(
                  l10n.txEmptyCta,
                  style: CleverTypography.labelWeight(
                    FontWeight.w600,
                  ).copyWith(color: CleverColors.textOnDark),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
