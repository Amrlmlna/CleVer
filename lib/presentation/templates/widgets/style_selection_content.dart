import 'package:cached_network_image/cached_network_image.dart';
import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_micro_interactions/flutter_micro_interactions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/services/feedback_service.dart';
import '../../../core/services/payment_service.dart';
import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_motion.dart';
import '../../../core/theme/clever/clever_typography.dart';
import '../../../core/utils/subscription_formatter.dart';
import '../../../core/utils/template_display_name.dart';
import '../../../domain/entities/cv_template.dart';
import '../../auth/utils/auth_guard.dart';
import '../../common/widgets/clever/clever_atmospheric_card.dart';
import '../../common/widgets/clever/clever_button.dart';
import '../../common/widgets/clever/clever_loading_screen.dart';
import '../../common/widgets/clever/clever_offline_screen.dart';
import '../../common/widgets/clever/clever_scroll_fade.dart';
import '../../common/widgets/clever_page_scaffold.dart';
import '../../paywall/models/paywall_models.dart';
import '../../paywall/widgets/paywall_visuals.dart';
import '../../wallet/utils/transaction_presenter.dart';
import '../providers/template_provider.dart';
import '../providers/template_selection_controller.dart';
import '../utils/template_catalog_meta.dart';
import 'locked_overlay.dart';
import 'template_grid_item.dart';
import 'template_paper_hero.dart';

class StyleSelectionContent extends ConsumerStatefulWidget {
  final VoidCallback onExport;

  const StyleSelectionContent({super.key, required this.onExport});

  @override
  ConsumerState<StyleSelectionContent> createState() =>
      _StyleSelectionContentState();
}

class _StyleSelectionContentState extends ConsumerState<StyleSelectionContent> {
  TemplateCategory _category = TemplateCategory.all;
  bool _heroFromSpotlight = false;

  Future<void> _openPaywall({String? templateId}) async {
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
      await refreshTemplatesAfterPurchase(
        invalidate: () => ref.invalidate(templatesProvider),
        readFuture: () => ref.read(templatesProvider.future),
      );
      if (!mounted) return;
      ref.invalidate(templateSelectionControllerProvider);
      if (templateId != null) {
        ref
            .read(templateSelectionControllerProvider.notifier)
            .selectStyle(templateId);
      }
    }
  }

  String _categoryLabel(TemplateCategory category, AppLocalizations l10n) {
    return switch (category) {
      TemplateCategory.all => l10n.templateTabAll,
      TemplateCategory.popular => l10n.templateTabPopular,
      TemplateCategory.bumnBank => l10n.templateTabBumnBank,
      TemplateCategory.campus => l10n.templateTabCampus,
      TemplateCategory.global => l10n.templateTabGlobal,
      TemplateCategory.roles => l10n.templateTabRoles,
    };
  }

  String _resolveDisplayName(CVTemplate template, AppLocalizations l10n) {
    final mapped = templateDisplayName(template.id, l10n);
    return mapped == template.id ? template.name : mapped;
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(templateSelectionControllerProvider);
    final l10n = AppLocalizations.of(context)!;
    final isIndonesian = Localizations.localeOf(context).languageCode == 'id';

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
    final maxFree = templates.isEmpty ? 2 : templates.first.maxFreeGenerations;
    final remainingFree = templates.isEmpty
        ? 0
        : (maxFree - templates.first.currentUsage).clamp(0, maxFree);

    final selectedTemplate = templates.isEmpty
        ? null
        : templates.firstWhere(
            (t) => t.id == selectedStyleId,
            orElse: () => templates.first,
          );
    final selectedDisplayName = selectedTemplate == null
        ? l10n.previewTemplate
        : _resolveDisplayName(selectedTemplate, l10n);

    final spotlight = _category == TemplateCategory.all
        ? spotlightTemplates(templates)
        : const <CVTemplate>[];
    final visibleTemplates = filterTemplates(templates, _category);
    final heroInSpotlight =
        _heroFromSpotlight &&
        spotlight.any((t) => t.id == selectedStyleId && !t.isLocked);

    return CleverPageScaffold(
      title: l10n.selectTemplate,
      showBack: true,
      body: CleverScrollFade(
        scrollAwareBottomFadeHeight: 28,
        child: CustomScrollView(
          slivers: [
            if (templates.isNotEmpty)
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                sliver: SliverToBoxAdapter(
                  child: _QuotaStrip(
                    isSubscribed: isSubscribed,
                    allLocked: allLocked,
                    totalTemplates: templates.length,
                    remainingFree: remainingFree,
                    maxFree: maxFree,
                    expiryDate: templates.first.subscriptionExpiry,
                    onOpenPaywall: _openPaywall,
                  ),
                ),
              ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(24, 14, 24, 0),
              sliver: SliverToBoxAdapter(
                child: _CategoryTabBar(
                  selected: _category,
                  labelOf: (c) => _categoryLabel(c, l10n),
                  onSelected: (next) {
                    if (next == _category) return;
                    CleverFeedback.selection();
                    setState(() {
                      _category = next;
                      if (next != TemplateCategory.all) {
                        _heroFromSpotlight = false;
                      }
                    });
                  },
                ),
              ),
            ),
            if (spotlight.isNotEmpty) ...[
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(24, 18, 24, 10),
                sliver: SliverToBoxAdapter(
                  child: Text(
                    l10n.templateSpotlightTitle,
                    style: GoogleFonts.inter(
                      fontSize: 15,
                      height: 20 / 15,
                      fontWeight: FontWeight.w600,
                      color: CleverColors.textPrimary,
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 138,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    itemCount: spotlight.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 12),
                    itemBuilder: (context, index) {
                      final template = spotlight[index];
                      final isSelected =
                          template.id == selectedStyleId && !template.isLocked;
                      return _SpotlightCard(
                        template: template,
                        displayName: _resolveDisplayName(template, l10n),
                        eyebrow: templateShortMeta(
                          template,
                          isIndonesian: isIndonesian,
                        ),
                        description: templateLocalizedDescription(
                          template,
                          isIndonesian: isIndonesian,
                        ),
                        isSelected: isSelected,
                        enableHero: isSelected && heroInSpotlight,
                        onTap: () {
                          if (template.isLocked) {
                            _openPaywall(templateId: template.id);
                          } else if (isSelected) {
                            setState(() => _heroFromSpotlight = true);
                            widget.onExport();
                          } else {
                            CleverFeedback.selection();
                            setState(() => _heroFromSpotlight = true);
                            ref
                                .read(
                                  templateSelectionControllerProvider.notifier,
                                )
                                .selectStyle(template.id);
                          }
                        },
                      );
                    },
                  ),
                ),
              ),
            ],
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(24, 18, 24, 12),
              sliver: SliverToBoxAdapter(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        _category == TemplateCategory.all
                            ? l10n.templateAllSectionTitle
                            : _categoryLabel(_category, l10n),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(
                          fontSize: 15,
                          height: 20 / 15,
                          fontWeight: FontWeight.w600,
                          color: CleverColors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      l10n.templateFormatCount(visibleTemplates.length),
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        height: 16 / 12,
                        fontWeight: FontWeight.w400,
                        color: CleverColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.65,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 18,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final template = visibleTemplates[index];
                    final isSelected = template.id == selectedStyleId;
                    return TemplateGridItem(
                      template: template,
                      displayName: _resolveDisplayName(template, l10n),
                      subtitle: templateShortMeta(
                        template,
                        isIndonesian: isIndonesian,
                      ),
                      isSelected: isSelected,
                      enableHero:
                          isSelected && !heroInSpotlight && !template.isLocked,
                      onTap: () {
                        if (template.isLocked) {
                          _openPaywall(templateId: template.id);
                        } else {
                          CleverFeedback.selection();
                          setState(() => _heroFromSpotlight = false);
                          ref
                              .read(
                                templateSelectionControllerProvider.notifier,
                              )
                              .selectStyle(template.id);
                        }
                      },
                    );
                  },
                  childCount: visibleTemplates.length,
                ),
              ),
            ),
          ],
        ),
      ),
      bottomBarDecoration: BoxDecoration(
        color: CleverColors.bgCanvas,
        border: Border(
          top: BorderSide(
            color: CleverColors.borderSubtle.withValues(alpha: 0.4),
            width: 1,
          ),
        ),
      ),
      bottomBarPadding: const EdgeInsets.fromLTRB(24, 14, 24, 20),
      bottomBar: allLocked
          ? PaywallPrimaryCta(
              label: l10n.templateUnlockAllCta,
              onTap: _openPaywall,
            )
          : CleverButton(
              label: selectedTemplate == null
                  ? l10n.previewTemplate
                  : l10n.previewNamedTemplate(selectedDisplayName),
              onTap: widget.onExport,
            ),
    );
  }
}

class _QuotaStrip extends StatelessWidget {
  const _QuotaStrip({
    required this.isSubscribed,
    required this.allLocked,
    required this.totalTemplates,
    required this.remainingFree,
    required this.maxFree,
    required this.expiryDate,
    required this.onOpenPaywall,
  });

  final bool isSubscribed;
  final bool allLocked;
  final int totalTemplates;
  final int remainingFree;
  final int maxFree;
  final DateTime? expiryDate;
  final VoidCallback onOpenPaywall;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    if (isSubscribed) {
      final isLifetime =
          expiryDate != null &&
          TransactionPresenter.isLifetimeExpiry(expiryDate, DateTime.now());
      final remaining = expiryDate != null && !isLifetime
          ? SubscriptionFormatter.formatRemainingTime(expiryDate!, l10n)
          : '';
      final statusRight = isLifetime
          ? l10n.subscriptionTierLifetime
          : (remaining.isNotEmpty ? l10n.templateProActiveDays(remaining) : '');

      return CleverAtmosphericCard(
        borderRadius: 14,
        skyOpacity: 0.28,
        goldOpacity: 0.34,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        child: Row(
          children: [
            Expanded(
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: 'Pro',
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        height: 18 / 13,
                        fontWeight: FontWeight.w600,
                        color: CleverColors.textLink,
                      ),
                    ),
                    TextSpan(
                      text: ' · ${l10n.templateProUnlocked(totalTemplates)}',
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        height: 18 / 13,
                        fontWeight: FontWeight.w500,
                        color: CleverColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (statusRight.isNotEmpty) ...[
              const SizedBox(width: 8),
              Text(
                statusRight,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  height: 16 / 12,
                  fontWeight: FontWeight.w400,
                  color: CleverColors.textSecondary,
                ),
              ),
            ],
          ],
        ),
      );
    }

    if (allLocked) {
      return TapFeedback.scale(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onOpenPaywall,
          child: CleverAtmosphericCard(
            borderRadius: 18,
            padding: const EdgeInsets.all(16),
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
                const _ProLinkText(),
              ],
            ),
          ),
        ),
      );
    }

    final safeMax = maxFree > 0 ? maxFree : 1;
    final ratio = (remainingFree / safeMax).clamp(0.0, 1.0);

    return TapFeedback.scale(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onOpenPaywall,
        child: CleverAtmosphericCard(
          borderRadius: 18,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.templateQuotaProgress(remainingFree, maxFree),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        height: 18 / 13,
                        fontWeight: FontWeight.w600,
                        color: CleverColors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  const _ProLinkText(),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: SizedBox(
                  height: 4,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      const ColoredBox(color: CleverColors.surfaceSelected),
                      FractionallySizedBox(
                        alignment: Alignment.centerLeft,
                        widthFactor: ratio,
                        child: const ColoredBox(
                          color: CleverColors.surfaceInverse,
                        ),
                      ),
                    ],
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

class _ProLinkText extends StatelessWidget {
  const _ProLinkText();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Pro',
          style: GoogleFonts.inter(
            fontSize: 13,
            height: 18 / 13,
            fontWeight: FontWeight.w600,
            color: CleverColors.textLink,
          ),
        ),
        const SizedBox(width: 2),
        const Icon(
          Icons.north_east_rounded,
          size: 14,
          color: CleverColors.textLink,
        ),
      ],
    );
  }
}

class _CategoryTabBar extends StatelessWidget {
  const _CategoryTabBar({
    required this.selected,
    required this.labelOf,
    required this.onSelected,
  });

  final TemplateCategory selected;
  final String Function(TemplateCategory) labelOf;
  final ValueChanged<TemplateCategory> onSelected;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: CleverColors.borderSubtle.withValues(alpha: 0.45),
            width: 1,
          ),
        ),
      ),
      child: SizedBox(
        height: 36,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: TemplateCategory.values.length,
          separatorBuilder: (_, _) => const SizedBox(width: 18),
          itemBuilder: (context, index) {
            final category = TemplateCategory.values[index];
            final active = category == selected;
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onSelected(category),
              child: IntrinsicWidth(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(bottom: 9),
                      child: Text(
                        labelOf(category),
                        maxLines: 1,
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          height: 20 / 14,
                          fontWeight: active
                              ? FontWeight.w600
                              : FontWeight.w400,
                          color: active
                              ? CleverColors.textPrimary
                              : CleverColors.textSecondary,
                        ),
                      ),
                    ),
                    AnimatedContainer(
                      duration: CleverMotion.fast,
                      curve: CleverMotion.easeOut,
                      height: 2,
                      decoration: BoxDecoration(
                        color: active
                            ? CleverColors.surfaceInverse
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(1),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _SpotlightCard extends StatelessWidget {
  const _SpotlightCard({
    required this.template,
    required this.displayName,
    required this.eyebrow,
    required this.description,
    required this.isSelected,
    required this.enableHero,
    required this.onTap,
  });

  final CVTemplate template;
  final String displayName;
  final String eyebrow;
  final String description;
  final bool isSelected;
  final bool enableHero;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TapFeedback.scale(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          width: 268,
          child: CleverAtmosphericCard(
            borderRadius: 20,
            skyOpacity: 0.30,
            goldOpacity: 0.34,
            border: isSelected
                ? Border.all(color: CleverColors.surfaceInverse, width: 1.5)
                : null,
            padding: const EdgeInsets.fromLTRB(12, 12, 14, 12),
            child: Row(
              children: [
                SizedBox(
                  width: 80,
                  height: 114,
                  child: TemplatePaperHero(
                    templateId: template.id,
                    imageUrl: template.thumbnailUrl,
                    enabled: enableHero,
                    beginRadius: 5,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(5),
                        boxShadow: [
                          BoxShadow(
                            color: CleverColors.surfaceInverse.withValues(
                              alpha: 0.10,
                            ),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(5),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            template.thumbnailUrl.isEmpty
                                ? const Center(
                                    child: Icon(
                                      Icons.description_outlined,
                                      color: CleverColors.textSecondary,
                                      size: 20,
                                    ),
                                  )
                                : CachedNetworkImage(
                                    imageUrl: template.thumbnailUrl,
                                    fit: BoxFit.cover,
                                    memCacheHeight: 400,
                                    placeholder: (_, _) =>
                                        const ColoredBox(color: Colors.white),
                                    errorWidget: (_, _, _) => const ColoredBox(
                                      color: Colors.white,
                                      child: Center(
                                        child: Icon(
                                          Icons.description_outlined,
                                          color: CleverColors.textSecondary,
                                          size: 20,
                                        ),
                                      ),
                                    ),
                                  ),
                            if (template.isLocked) const LockedOverlay(),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        eyebrow,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          height: 14 / 11,
                          fontWeight: FontWeight.w500,
                          color: CleverColors.textAccent,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(
                          fontSize: 16,
                          height: 20 / 16,
                          fontWeight: FontWeight.w600,
                          color: CleverColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          height: 17 / 12,
                          fontWeight: FontWeight.w400,
                          color: CleverColors.textSecondary,
                        ),
                      ),
                    ],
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
