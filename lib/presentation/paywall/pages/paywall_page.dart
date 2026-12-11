import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_micro_interactions/flutter_micro_interactions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/services/analytics_service.dart';
import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_dimensions.dart';
import '../../../core/theme/clever/clever_motion.dart';
import '../../../core/theme/clever/clever_typography.dart';
import '../../../core/utils/custom_snackbar.dart';
import '../../common/widgets/clever/clever_lottery_text.dart';
import '../../legal/data/clever_legal_doc.dart';
import '../../legal/pages/clever_legal_page.dart';
import '../../onboarding/providers/clever_welcome_provider.dart';
import '../../templates/providers/template_provider.dart';
import '../../wallet/providers/transaction_provider.dart';
import '../models/paywall_models.dart';
import '../providers/paywall_controller.dart';
import '../widgets/downsell_sheet.dart';
import '../widgets/pass_activated_sheet.dart';
import '../widgets/paywall_pending_sheet.dart';
import '../widgets/paywall_visuals.dart';

/// Main v2.0 Paywall screen matching Figma `01 · Main Paywall (Tahunan)` (`814:1639`)
/// and `02 · Main Paywall (Bulanan)` (`818:1818`).
class PaywallPage extends ConsumerStatefulWidget {
  final PaywallCatalog catalog;
  final PaywallSource source;
  final String? templateId;
  final PaywallGateway? gateway;
  final AnalyticsService? analytics;

  const PaywallPage({
    super.key,
    required this.catalog,
    required this.source,
    this.templateId,
    this.gateway,
    this.analytics,
  });

  static Future<PaywallResultAction> show(
    BuildContext context, {
    required PaywallCatalog catalog,
    required PaywallSource source,
    String? templateId,
    PaywallGateway? gateway,
    AnalyticsService? analytics,
  }) async {
    final result = await Navigator.of(context, rootNavigator: true).push<
      PaywallResultAction
    >(
      PageRouteBuilder<PaywallResultAction>(
        fullscreenDialog: true,
        transitionDuration: CleverMotion.sheet,
        reverseTransitionDuration: const Duration(milliseconds: 220),
        pageBuilder: (_, _, _) => PaywallPage(
          catalog: catalog,
          source: source,
          templateId: templateId,
          gateway: gateway,
          analytics: analytics,
        ),
        transitionsBuilder: (context, animation, _, child) {
          final isReverse = animation.status == AnimationStatus.reverse;
          if (CleverMotion.reduceMotion(context)) {
            return FadeTransition(
              opacity: animation.drive(
                CurveTween(curve: isReverse ? Curves.easeIn : Curves.easeOut),
              ),
              child: child,
            );
          }
          final curve = isReverse
              ? CleverMotion.exitCurve
              : CleverMotion.drawer;
          return SlideTransition(
            position: animation.drive(
              Tween<Offset>(
                begin: const Offset(0, 1.0),
                end: Offset.zero,
              ).chain(CurveTween(curve: curve)),
            ),
            child: child,
          );
        },
      ),
    );
    return result ?? PaywallResultAction.dismissed;
  }

  @override
  ConsumerState<PaywallPage> createState() => _PaywallPageState();
}

class _PaywallPageState extends ConsumerState<PaywallPage> {
  late final PaywallController _controller;
  bool _allowImmediatePop = false;

  @override
  void initState() {
    super.initState();
    final isSubscribed =
        ref.read(templatesProvider).valueOrNull?.any((t) => t.isSubscribed) ??
        false;
    _controller = PaywallController(
      catalog: widget.catalog,
      gateway: widget.gateway ?? RevenueCatPaywallGateway(),
      analytics: widget.analytics ?? AnalyticsService(),
      onEntitlementUnlocked: () {
        ref.invalidate(templatesProvider);
        ref.invalidate(transactionHistoryProvider);
      },
      source: widget.source,
      templateId: widget.templateId,
      isAlreadySubscribed: isSubscribed,
    );

    if (!widget.catalog.hasMainPlans && widget.catalog.hasDownsellPlans) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _openDownsellSheet();
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _finish(PaywallResultAction action) {
    if (!mounted) return;
    _allowImmediatePop = true;
    Navigator.of(context).pop(action);
  }

  Future<void> _handleExitAttempt() async {
    if (_controller.state.isBusy) return;

    if (!_controller.state.canShowDownsell) {
      _controller.recordDismissed(
        afterDownsell: _controller.state.hasShownDownsell,
      );
      _finish(PaywallResultAction.dismissed);
      return;
    }

    await _openDownsellSheet();
  }

  Future<void> _openDownsellSheet() async {
    final downsellResult = await DownsellSheet.show(
      context,
      controller: _controller,
      onError: (msg) {
        if (mounted) CustomSnackBar.showError(context, msg);
      },
    );

    if (!mounted) return;
    switch (downsellResult) {
      case DownsellAction.backToAnnual:
        _controller.setAnnual(true);
      case DownsellAction.purchased:
        final success = _controller.state.successData;
        if (success == null) {
          _finish(PaywallResultAction.purchasedDownload);
          return;
        }
        final action = await PassActivatedSheet.show(
          context,
          data: success,
          source: widget.source,
        );
        _finish(action);
      case DownsellAction.pendingPayment:
        await PaywallPendingSheet.show(context);
        _finish(PaywallResultAction.dismissed);
      case DownsellAction.dismissAll:
        _controller.recordDismissed(afterDownsell: true);
        _finish(PaywallResultAction.dismissed);
    }
  }

  Future<void> _handleMainPurchase(AppLocalizations l10n) async {
    final outcome = await _controller.purchase(fromDownsell: false);
    if (!mounted) return;

    switch (outcome) {
      case PurchaseSuccess(:final data):
        final action = await PassActivatedSheet.show(
          context,
          data: data,
          source: widget.source,
        );
        _finish(action);
      case PurchasePendingPayment():
        await PaywallPendingSheet.show(context);
        _finish(PaywallResultAction.dismissed);
      case PurchaseFailure():
        CustomSnackBar.showError(context, l10n.paywallErrorGeneric);
      case PurchaseCancelled():
        break;
    }
  }

  Future<void> _handleRestore(AppLocalizations l10n) async {
    final outcome = await _controller.restore();
    if (!mounted) return;
    switch (outcome) {
      case RestoreOutcome.restored:
        CustomSnackBar.showSuccess(context, l10n.paywallRestoreSuccess);
        _finish(PaywallResultAction.purchasedDownload);
      case RestoreOutcome.empty:
        CustomSnackBar.showInfo(context, l10n.paywallRestoreEmpty);
      case RestoreOutcome.error:
        CustomSnackBar.showError(context, l10n.paywallErrorGeneric);
    }
  }

  void _openLegal(CleverLegalDoc doc) {
    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute(builder: (_) => CleverLegalPage(doc: doc)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    ref.listen(templatesProvider, (_, next) {
      final isSubscribed =
          next.valueOrNull?.any((t) => t.isSubscribed) ?? false;
      _controller.setAlreadySubscribed(isSubscribed);
    });
    final appsPerDay = ref.watch(
      cleverWelcomeProvider.select((s) => s.applicationsPerDay),
    );
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return PopScope(
      canPop: _allowImmediatePop || _controller.state.activeMainPackage == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _handleExitAttempt();
        }
      },
      child: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) {
          final state = _controller.state;
          final activePkg = state.activeMainPackage;
          if (activePkg == null) {
            if (state.catalog.hasDownsellPlans) {
              return const Scaffold(
                backgroundColor: CleverColors.bgCanvas,
                body: Stack(
                  fit: StackFit.expand,
                  children: [PaywallPrismaticBackdrop(intensity: 0.72)],
                ),
              );
            }
            return Scaffold(
              backgroundColor: CleverColors.bgCanvas,
              body: SafeArea(
                child: Column(
                  children: [
                    Align(
                      alignment: Alignment.centerRight,
                      child: IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => _finish(PaywallResultAction.dismissed),
                      ),
                    ),
                    Expanded(
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.all(CleverSpacing.space24),
                          child: Text(
                            l10n.paywallErrorNoProducts,
                            textAlign: TextAlign.center,
                            style: CleverTypography.body.copyWith(
                              color: CleverColors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          final isAnnual = state.isAnnualSelected;
          final headline = widget.source == PaywallSource.wallet
              ? l10n.paywallHeadlineWallet
              : l10n.paywallHeadlineDefault;
          final subtitle = widget.source == PaywallSource.wallet
              ? l10n.paywallSubtitleWallet
              : l10n.paywallSubtitleDefault;

          final annualPkg = state.catalog.annual;
          final monthlyPkg = state.catalog.monthly;
          final hasToggle = annualPkg != null && monthlyPkg != null;

          final int? savingsPercent = hasToggle
              ? PaywallPriceFormatter.savingsPercent(annualPkg, monthlyPkg)
              : null;
          final String? formattedAnnualSavings = hasToggle
              ? PaywallPriceFormatter.formatCurrency(
                  PaywallPriceFormatter.annualSavingsAmount(
                    annualPkg,
                    monthlyPkg,
                  ),
                  samplePriceString: annualPkg.storeProduct.priceString,
                  currencyCode: annualPkg.storeProduct.currencyCode,
                )
              : null;

          final displayPrice = PaywallPriceFormatter.normalizeDisplayPrice(
            activePkg.storeProduct.priceString,
          );

          final String metaBottomLine;
          final Color metaBottomColor;
          final String sublineText;
          final Color sublineColor;

          if (isAnnual) {
            final equivMonthly = PaywallPriceFormatter.formatCurrency(
              activePkg.storeProduct.price / 12,
              samplePriceString: displayPrice,
              currencyCode: activePkg.storeProduct.currencyCode,
            );
            metaBottomLine = l10n.paywallEquivalentMonthly(equivMonthly);
            metaBottomColor = CleverColors.textSuccess;

            final perApp = PaywallPriceFormatter.formatCurrency(
              PaywallPriceFormatter.perApplicationCost(activePkg, appsPerDay),
              samplePriceString: displayPrice,
              currencyCode: activePkg.storeProduct.currencyCode,
            );
            sublineText = formattedAnnualSavings != null
                ? l10n.paywallAnnualSavingsSubline(
                    formattedAnnualSavings,
                    perApp,
                  )
                : '';
            sublineColor = CleverColors.textSecondary;
          } else {
            final perDay = PaywallPriceFormatter.formatCurrency(
              activePkg.storeProduct.price / 30,
              samplePriceString: displayPrice,
              currencyCode: activePkg.storeProduct.currencyCode,
            );
            metaBottomLine = l10n.paywallPerDayFlexible(perDay);
            metaBottomColor = CleverColors.textPrimary;

            sublineText = formattedAnnualSavings != null
                ? l10n.paywallMonthlyNudge(formattedAnnualSavings)
                : '';
            sublineColor = CleverColors.textSuccess;
          }

          final ctaLabel = isAnnual
              ? l10n.paywallCtaAnnual(displayPrice)
              : l10n.paywallCtaMonthly(displayPrice);

          final billingLine = PaywallPriceFormatter.isPrepaid(activePkg)
              ? l10n.paywallFooterPrepaid
              : l10n.paywallFooterAutoRenew;
          final reduceMotion = CleverMotion.reduceMotion(context);
          final spinDirection = isAnnual ? 1 : -1;

          return Scaffold(
            backgroundColor: CleverColors.bgCanvas,
            body: Stack(
              fit: StackFit.expand,
              children: [
                PaywallPrismaticBackdrop(intensity: isAnnual ? 1.0 : 0.72),
                SafeArea(
                  bottom: false,
                  child: CustomScrollView(
                    slivers: [
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: Padding(
                            padding: EdgeInsets.fromLTRB(
                              CleverSpacing.space24,
                              CleverSpacing.space12,
                              CleverSpacing.space24,
                              28 + bottomInset,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _PaywallTopBar(
                                  onClose: _handleExitAttempt,
                                  enabled: !state.isBusy,
                                ),
                                const SizedBox(height: 26),
                                Text(
                                  headline,
                                  style: CleverTypography.h1.copyWith(
                                    color: CleverColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: CleverSpacing.space8),
                                Text(
                                  subtitle,
                                  style: CleverTypography.body.copyWith(
                                    color: CleverColors.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 26),
                                _FeatureRow(
                                  icon: Icons.file_download_outlined,
                                  label: l10n.paywallFeatureUnlimitedDownloads,
                                ),
                                const SizedBox(height: 14),
                                _FeatureRow(
                                  icon: Icons.grid_view_outlined,
                                  label: l10n.paywallFeatureAllTemplates,
                                ),
                                const SizedBox(height: 14),
                                _FeatureRow(
                                  icon: Icons.auto_awesome_outlined,
                                  label: l10n.paywallFeatureAiTailoring,
                                ),
                                const SizedBox(height: 14),
                                _FeatureRow(
                                  icon: Icons.verified_user_outlined,
                                  label: l10n.paywallFeatureAdFree,
                                ),
                                const Spacer(),
                                const SizedBox(height: CleverSpacing.space24),
                                if (hasToggle) ...[
                                  _BillingTogglePill(
                                    label: l10n.paywallAnnualToggleLabel,
                                    savingsLabel: savingsPercent != null &&
                                            savingsPercent > 0
                                        ? l10n.paywallSavePercent(savingsPercent)
                                        : null,
                                    value: isAnnual,
                                    onChanged: _controller.setAnnual,
                                  ),
                                  const SizedBox(height: CleverSpacing.space16),
                                ],
                                Padding(
                                  padding: const EdgeInsets.only(left: 2),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      CleverLotterySwitcher(
                                        direction: spinDirection,
                                        travel: 34,
                                        enabled: !reduceMotion,
                                        child: Row(
                                          key: ValueKey(activePkg.identifier),
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          children: [
                                            PaywallPriceText(
                                              priceString: displayPrice,
                                            ),
                                            const SizedBox(width: 14),
                                            Flexible(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    isAnnual
                                                        ? l10n.paywallPerYear
                                                        : l10n.paywallPerMonth,
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: CleverTypography
                                                        .label
                                                        .copyWith(
                                                          color: CleverColors
                                                              .textSecondary,
                                                        ),
                                                  ),
                                                  const SizedBox(height: 1),
                                                  Text(
                                                    metaBottomLine,
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: CleverTypography
                                                        .labelWeight(
                                                          FontWeight.w600,
                                                        )
                                                        .copyWith(
                                                          color:
                                                              metaBottomColor,
                                                        ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      if (sublineText.isNotEmpty) ...[
                                        const SizedBox(height: 4),
                                        CleverLotterySwitcher(
                                          direction: spinDirection,
                                          travel: 18,
                                          enabled: !reduceMotion,
                                          child: Text(
                                            sublineText,
                                            key: ValueKey(
                                              '${activePkg.identifier}:$sublineText',
                                            ),
                                            style: GoogleFonts.inter(
                                              fontSize: 12,
                                              height: 16 / 12,
                                              fontWeight: isAnnual
                                                  ? FontWeight.w400
                                                  : FontWeight.w500,
                                              color: sublineColor,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                const SizedBox(height: CleverSpacing.space16),
                                PaywallPrimaryCta(
                                  label: ctaLabel,
                                  isLoading: state.isBusy,
                                  labelDirection: spinDirection,
                                  onTap: () => _handleMainPurchase(l10n),
                                ),
                                const SizedBox(height: CleverSpacing.space16),
                                Column(
                                  children: [
                                    CleverLotterySwitcher(
                                      alignment: Alignment.center,
                                      direction: spinDirection,
                                      travel: 16,
                                      enabled: !reduceMotion,
                                      child: Text(
                                        billingLine,
                                        key: ValueKey(billingLine),
                                        textAlign: TextAlign.center,
                                        style: CleverTypography.microWeight(
                                          FontWeight.w500,
                                        ).copyWith(
                                          color: CleverColors.textSecondary,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Wrap(
                                      alignment: WrapAlignment.center,
                                      crossAxisAlignment:
                                          WrapCrossAlignment.center,
                                      children: [
                                        _FooterLink(
                                          label: l10n.paywallRestore,
                                          onTap: state.isBusy
                                              ? null
                                              : () => _handleRestore(l10n),
                                        ),
                                        _FooterDot(),
                                        _FooterLink(
                                          label: l10n.paywallTerms,
                                          onTap: () =>
                                              _openLegal(CleverLegalDoc.terms),
                                        ),
                                        _FooterDot(),
                                        _FooterLink(
                                          label: l10n.paywallPrivacy,
                                          onTap: () => _openLegal(
                                            CleverLegalDoc.privacy,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      );
  }
}

class _PaywallTopBar extends StatelessWidget {
  final VoidCallback onClose;
  final bool enabled;

  const _PaywallTopBar({required this.onClose, required this.enabled});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: ShaderMask(
            shaderCallback: (bounds) => const RadialGradient(
              center: Alignment.topLeft,
              radius: 1.4,
              colors: [
                PaywallPalette.proGradientStart,
                PaywallPalette.proGradientEnd,
              ],
            ).createShader(bounds),
            child: Text(
              'Pro',
              style: GoogleFonts.inter(
                fontSize: 31.5,
                height: 42 / 31.5,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ),
        TapFeedback.scale(
          child: GestureDetector(
            key: const Key('paywall_close_button'),
            behavior: HitTestBehavior.opaque,
            onTap: enabled ? onClose : null,
            child: SizedBox(
              width: CleverSizes.touchMin,
              height: CleverSizes.touchMin,
              child: Center(
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: const BoxDecoration(
                    color: CleverColors.surfaceSelected,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.close_rounded,
                    size: 16,
                    color: CleverColors.textPrimary,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _FeatureRow extends StatelessWidget {
  final IconData icon;
  final String label;

  const _FeatureRow({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 20,
          height: 20,
          child: Center(
            child: Icon(icon, size: 17, color: CleverColors.textPrimary),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 15,
              height: 22 / 15,
              fontWeight: FontWeight.w500,
              color: CleverColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}

class _BillingTogglePill extends StatelessWidget {
  final String label;
  final String? savingsLabel;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _BillingTogglePill({
    required this.label,
    required this.savingsLabel,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: const Key('paywall_annual_toggle'),
      behavior: HitTestBehavior.opaque,
      onTap: () => onChanged(!value),
      child: Container(
        height: 48,
        padding: const EdgeInsets.only(left: 16, right: 7),
        decoration: BoxDecoration(
          color: CleverColors.surfaceSelected,
          borderRadius: BorderRadius.circular(CleverRadius.chip),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.inter(
                        fontSize: 15,
                        height: 22 / 15,
                        fontWeight: FontWeight.w600,
                        color: CleverColors.textPrimary,
                      ),
                    ),
                  ),
                  if (savingsLabel != null) ...[
                    const SizedBox(width: CleverSpacing.space8),
                    PaywallMintPill(label: savingsLabel!),
                  ],
                ],
              ),
            ),
            const SizedBox(width: CleverSpacing.space8),
            AnimatedContainer(
              duration: CleverMotion.transition,
              curve: CleverMotion.transitionCurve,
              width: 50,
              height: 32,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: value
                    ? CleverColors.surfaceInverse
                    : PaywallPalette.switchTrackOff,
                borderRadius: BorderRadius.circular(CleverRadius.chip),
              ),
              child: AnimatedAlign(
                duration: CleverMotion.transition,
                curve: CleverMotion.transitionCurve,
                alignment: value ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  width: 26,
                  height: 26,
                  decoration: const BoxDecoration(
                    color: CleverColors.bgCanvas,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FooterLink extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;

  const _FooterLink({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        child: Text(
          label,
          style: CleverTypography.microWeight(
            FontWeight.w500,
          ).copyWith(color: CleverColors.textSecondary),
        ),
      ),
    );
  }
}

class _FooterDot extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Text(
        '·',
        style: CleverTypography.microWeight(
          FontWeight.w500,
        ).copyWith(color: CleverColors.textSecondary),
      ),
    );
  }
}
