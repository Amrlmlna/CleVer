import 'package:cached_network_image/cached_network_image.dart';
import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_micro_interactions/flutter_micro_interactions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/services/analytics_service.dart';
import '../../../../core/theme/clever/clever_colors.dart';
import '../../../../core/theme/clever/clever_dimensions.dart';
import '../../../../core/utils/template_display_name.dart';
import '../../../core/providers/locale_provider.dart';
import '../../../core/router/app_routes.dart';
import '../../auth/utils/auth_guard.dart';
import '../../common/widgets/clever/clever_button.dart';
import '../../common/widgets/clever/clever_lottery_text.dart';
import '../../common/widgets/clever_page_scaffold.dart';
import '../../common/widgets/swipe_to_confirm_button.dart';
import '../../cv/providers/cv_download_provider.dart';
import '../../cv/providers/cv_generation_provider.dart';
import '../../home/providers/paywall_provider.dart';
import '../../home/providers/review_check_provider.dart';
import '../../paywall/models/paywall_models.dart';
import '../../paywall/widgets/export_pro_prompt_dialog.dart';
import '../../profile/providers/profile_provider.dart';
import '../providers/template_provider.dart';
import '../utils/template_catalog_meta.dart';
import '../utils/template_photo_uploader.dart';
import '../widgets/photo_required_bottom_sheet.dart';
import '../widgets/photo_toggle_settings.dart';
import '../widgets/template_carousel_preview.dart';

class TemplatePreviewPage extends ConsumerStatefulWidget {
  const TemplatePreviewPage({super.key});

  @override
  ConsumerState<TemplatePreviewPage> createState() =>
      _TemplatePreviewPageState();
}

class _TemplatePreviewPageState extends ConsumerState<TemplatePreviewPage> {
  bool _usePhoto = true;
  bool _isUploading = false;
  bool _exportInProgress = false;
  bool _didSyncInitialPage = false;
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.80, initialPage: 1);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      AnalyticsService().trackGrowth('template_previewed', {
        'template_id': ref.read(cvCreationProvider).selectedStyle,
      });
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  String _initials(String fullName) {
    final parts = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  Future<void> _pickAndUploadPhoto() {
    return pickAndUploadProfilePhoto(
      context: context,
      ref: ref,
      source: ImageSource.gallery,
      onUploadingChanged: (val) {
        if (mounted) setState(() => _isUploading = val);
      },
    );
  }

  Future<void> _handleDownload() async {
    if (_exportInProgress) return;
    _exportInProgress = true;
    final attemptId = const Uuid().v4();
    final analytics = AnalyticsService();
    analytics.trackGrowth('export_requested', {'attempt_id': attemptId});
    try {
      await _requestDownload(attemptId);
    } finally {
      _exportInProgress = false;
    }
  }

  Future<void> _requestDownload(String attemptId) async {
    void blocked(String reason) {
      AnalyticsService().trackGrowth('export_blocked', {
        'attempt_id': attemptId,
        'reason': reason,
      });
    }

    final creationState = ref.read(cvCreationProvider);
    final selectedStyleId = creationState.selectedStyle;
    final templates = ref.read(templatesProvider).value ?? [];
    if (templates.isEmpty) {
      blocked('templates_unavailable');
      return;
    }
    var template = templates.firstWhere(
      (t) => t.id == selectedStyleId,
      orElse: () => templates.first,
    );

    if (_usePhoto && template.supportsPhoto) {
      final photoUrl = ref
          .read(profileControllerProvider)
          .currentProfile
          .photoUrl;
      final hasPhoto = photoUrl != null && photoUrl.isNotEmpty;

      if (!hasPhoto) {
        if (!mounted) return;
        final result = await PhotoRequiredBottomSheet.show(context);

        if (result == null) {
          blocked('photo_required_dismissed');
          return;
        }

        if (result == 'upload') {
          await _pickAndUploadPhoto();
          final newPhotoUrl = ref
              .read(profileControllerProvider)
              .currentProfile
              .photoUrl;
          if (newPhotoUrl == null || newPhotoUrl.isEmpty) {
            blocked('photo_unavailable');
            return;
          }
        } else if (result == 'switch') {
          setState(() => _usePhoto = false);
          if (template.previewUrls.length > 1 && _pageController.hasClients) {
            _pageController.animateToPage(
              0,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
            );
          }
        }
      }
    }

    final isDeviceBlocked =
        !template.isSubscribed &&
        (template.deviceLimitReached || ref.read(deviceLimitReachedProvider));
    if (isDeviceBlocked || template.isLocked) {
      if (!mounted) return;
      final attribution = ExportProPromptDialog.attribution(attemptId);
      final promptAction = await ExportProPromptDialog.show(
        context,
        attribution: attribution,
        state: isDeviceBlocked
            ? const ExportPromptState.deviceLimit()
            : const ExportPromptState.exhausted(),
        surface: 'template_preview',
      );
      if ((promptAction != ExportPromptAction.seeProPlans &&
              promptAction != ExportPromptAction.openSpin) ||
          !mounted) {
        blocked(isDeviceBlocked ? 'device_limit_reached' : 'template_locked');
        return;
      }

      if (!AuthGuard.check(
        context,
        featureTitle: AppLocalizations.of(context)!.authWallBuyCredits,
        featureDescription: AppLocalizations.of(
          context,
        )!.authWallBuyCreditsDesc,
      )) {
        blocked('auth_required');
        return;
      }

      final purchased = await ref.read(paywallPresenterProvider)(
        context,
        source: isDeviceBlocked
            ? PaywallSource.exportLimit402
            : PaywallSource.templateLocked,
        templateId: template.id,
        attribution: attribution,
        openSpinImmediately: promptAction == ExportPromptAction.openSpin,
      );
      if (!purchased || !mounted) {
        blocked(
          purchased
              ? 'navigation_ended'
              : (isDeviceBlocked ? 'device_limit_reached' : 'template_locked'),
        );
        return;
      }

      ref.read(deviceLimitReachedProvider.notifier).clear();
      final refreshedTemplates = await refreshTemplatesAfterPurchase(
        invalidate: () => ref.invalidate(templatesProvider),
        readFuture: () => ref.read(templatesProvider.future),
      );
      if (!mounted || refreshedTemplates.isEmpty) {
        blocked('templates_unavailable');
        return;
      }

      template = refreshedTemplates.firstWhere(
        (t) => t.id == selectedStyleId,
        orElse: () => refreshedTemplates.first,
      );
      if (template.isLocked || template.isDeviceBlocked) {
        blocked('template_still_locked');
        return;
      }
    }

    final globalLocale = ref.read(localeNotifierProvider).languageCode;
    final effectiveLocale =
        ref.read(cvCreationProvider).contentLocale ?? globalLocale;

    if (!mounted) return;
    await ref
        .read(cvDownloadProvider.notifier)
        .attemptDownload(
          context: context,
          attemptId: attemptId,
          styleId: template.id,
          locale: effectiveLocale,
          usePhoto: template.supportsPhoto && _usePhoto,
          onSuccess: (fromCache) async {
            if (!mounted) return;
            final container = ProviderScope.containerOf(context, listen: false);
            final latestIsSubscribed =
                template.isSubscribed ||
                (container
                        .read(templatesProvider)
                        .valueOrNull
                        ?.any((t) => t.isSubscribed) ??
                    false);

            ExportPromptState? nextPrompt;
            if (!latestIsSubscribed && !fromCache) {
              final remainingAfter =
                  (template.maxFreeGenerations - (template.currentUsage + 1))
                      .clamp(0, template.maxFreeGenerations);
              nextPrompt = remainingAfter > 0
                  ? ExportPromptState.remaining(
                      remainingAfter,
                      attemptId: attemptId,
                    )
                  : ExportPromptState.exhausted(attemptId: attemptId);
            }

            final prefs = await SharedPreferences.getInstance();
            await prefs.setBool('has_generated_at_least_one_cv', true);

            final returnPath =
                container.read(cvCreationProvider).exportReturnPath ??
                AppRoutes.home;
            if (mounted) {
              context.go(returnPath);
            }

            // Defer queuing until after context.go(returnPath) settles so
            // HomePage inside StatefulShellRoute cannot present & get torn down
            // by GoRouter clearing root-navigator routes.
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (nextPrompt != null) {
                container.read(pendingExportPromptProvider.notifier).state =
                    nextPrompt;
              }
              container.read(reviewCheckProvider.notifier).state++;
            });
          },
        );
  }

  void _openFullscreenPreview(BuildContext context, String imageUrl) {
    if (imageUrl.isEmpty) return;
    final l10n = AppLocalizations.of(context)!;
    showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: l10n.close,
      barrierColor: CleverColors.surfaceInverse.withValues(alpha: 0.85),
      transitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (dialogContext, _, _) => SafeArea(
        child: Stack(
          fit: StackFit.expand,
          children: [
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 56,
                ),
                child: InteractiveViewer(
                  minScale: 1,
                  maxScale: 4,
                  child: AspectRatio(
                    aspectRatio: 794 / 1123,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: ColoredBox(
                        color: Colors.white,
                        child: CachedNetworkImage(
                          imageUrl: imageUrl,
                          fit: BoxFit.contain,
                          errorWidget: (_, _, _) => const Center(
                            child: Icon(
                              Icons.broken_image_outlined,
                              color: CleverColors.textSecondary,
                              size: 32,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 12,
              right: 16,
              child: Semantics(
                button: true,
                label: l10n.close,
                child: GestureDetector(
                  onTap: () => Navigator.of(dialogContext).pop(),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(
                      color: CleverColors.bgCanvas,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.close_rounded,
                      size: 20,
                      color: CleverColors.textPrimary,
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isIndonesian = Localizations.localeOf(context).languageCode == 'id';
    final templatesAsync = ref.watch(templatesProvider);
    final creationState = ref.watch(cvCreationProvider);
    final downloadState = ref.watch(cvDownloadProvider);
    final profile = ref.watch(profileControllerProvider).currentProfile;
    final reduceMotion = MediaQuery.of(context).disableAnimations;

    final loadedTemplates = templatesAsync.valueOrNull ?? const [];
    final headerTemplate = loadedTemplates.isEmpty
        ? null
        : loadedTemplates.firstWhere(
            (t) => t.id == creationState.selectedStyle,
            orElse: () => loadedTemplates.first,
          );
    final activePreviewUrl = headerTemplate == null
        ? ''
        : (headerTemplate.previewUrls.isEmpty
              ? headerTemplate.thumbnailUrl
              : (headerTemplate.supportsPhoto &&
                        headerTemplate.previewUrls.length > 1 &&
                        _usePhoto
                    ? headerTemplate.previewUrls[1]
                    : headerTemplate.previewUrls.first));

    return CleverPageScaffold(
      title: l10n.previewCV,
      showBack: true,
      headerTrailing: activePreviewUrl.isEmpty
          ? null
          : TapFeedback.scale(
              child: IconButton(
                tooltip: l10n.templateZoomTooltip,
                onPressed: () =>
                    _openFullscreenPreview(context, activePreviewUrl),
                icon: const Icon(
                  Icons.open_in_full_rounded,
                  size: 20,
                  color: CleverColors.textOnInverse,
                ),
              ),
            ),
      body: templatesAsync.when(
        data: (templates) {
          if (templates.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      l10n.paywallErrorNoProducts,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: CleverColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    CleverButton(
                      label: l10n.retry,
                      onTap: () => ref.invalidate(templatesProvider),
                    ),
                  ],
                ),
              ),
            );
          }

          final template = templates.firstWhere(
            (t) => t.id == creationState.selectedStyle,
            orElse: () => templates.first,
          );
          final mappedName = templateDisplayName(template.id, l10n);
          final displayName =
              mappedName == template.id ? template.name : mappedName;

          if (!_didSyncInitialPage) {
            _didSyncInitialPage = true;
            final targetPage =
                template.supportsPhoto &&
                    template.previewUrls.length > 1 &&
                    _usePhoto
                ? 1
                : 0;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted &&
                  _pageController.hasClients &&
                  _pageController.page?.round() != targetPage) {
                _pageController.jumpToPage(targetPage);
              }
            });
          }

          return Padding(
            padding: const EdgeInsets.fromLTRB(24, 14, 24, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(12, 14, 12, 12),
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      color: CleverColors.surfaceSelected,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      children: [
                        Expanded(
                          child: TemplateCarouselPreview(
                            templateId: template.id,
                            previewUrls: template.previewUrls,
                            thumbnailUrl: template.thumbnailUrl,
                            supportsPhoto: template.supportsPhoto,
                            usePhoto: _usePhoto,
                            pageController: _pageController,
                            onTapPreview: activePreviewUrl.isEmpty
                                ? null
                                : () => _openFullscreenPreview(
                                    context,
                                    activePreviewUrl,
                                  ),
                            onPageChanged: (index) {
                              if (template.supportsPhoto &&
                                  template.previewUrls.length > 1) {
                                setState(() => _usePhoto = (index == 1));
                              }
                            },
                          ),
                        ),
                        if (template.supportsPhoto) ...[
                          const SizedBox(height: 12),
                          PhotoToggleSettings(
                            photoUrl: profile.photoUrl,
                            usePhoto: _usePhoto,
                            userInitials: _initials(profile.fullName),
                            onUploadingChanged: (val) =>
                                setState(() => _isUploading = val),
                            onToggleChanged: (val) {
                              setState(() => _usePhoto = val);
                              if (template.supportsPhoto &&
                                  template.previewUrls.length > 1 &&
                                  _pageController.hasClients) {
                                _pageController.animateToPage(
                                  val ? 1 : 0,
                                  duration: const Duration(milliseconds: 300),
                                  curve: Curves.easeInOut,
                                );
                              }
                            },
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    fontSize: 22,
                    height: 26 / 22,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.44,
                    color: CleverColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  templateFormatSpec(template, isIndonesian: isIndonesian),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    height: 16 / 12,
                    fontWeight: FontWeight.w400,
                    color: CleverColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  templateLocalizedDescription(
                    template,
                    isIndonesian: isIndonesian,
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    height: 19 / 13,
                    fontWeight: FontWeight.w400,
                    color: CleverColors.textPrimary.withValues(alpha: 0.85),
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  height: 1,
                  color: CleverColors.borderSubtle.withValues(alpha: 0.55),
                ),
              ],
            ),
          );
        },
        loading: () => Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CupertinoActivityIndicator(
                  radius: 13,
                  animating: !reduceMotion,
                  color: CleverColors.surfaceInverse,
                ),
                const SizedBox(height: 14),
                CleverLotteryText(
                  messages: [l10n.loadingPreview.toLowerCase()],
                  enabled: !reduceMotion,
                  slotHeight: 26,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    height: 20 / 14,
                    fontWeight: FontWeight.w500,
                    color: CleverColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
        error: (err, stack) => Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: CleverColors.surfaceField,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(
                  Icons.error_outline_rounded,
                  size: 30,
                  color: CleverColors.textDanger,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                l10n.templateLoadError(err.toString()),
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  height: 20 / 14,
                  color: CleverColors.textSecondary,
                ),
              ),
              const SizedBox(height: 20),
              CleverButton(
                label: l10n.retry,
                onTap: () => ref.invalidate(templatesProvider),
              ),
            ],
          ),
        ),
      ),
      bottomBarPadding: const EdgeInsets.fromLTRB(
        CleverSpacing.space24,
        CleverSpacing.space4,
        CleverSpacing.space24,
        CleverSpacing.space16,
      ),
      bottomBar: _buildBottomExportBar(context, downloadState, templatesAsync),
    );
  }

  Widget _buildBottomExportBar(
    BuildContext context,
    dynamic downloadState,
    AsyncValue templatesAsync,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final currentTemplates = ref.watch(templatesProvider).valueOrNull ?? [];
    final selectedId = ref.watch(cvCreationProvider).selectedStyle;
    final currentTemplate = currentTemplates.isEmpty
        ? null
        : currentTemplates.firstWhere(
            (t) => t.id == selectedId,
            orElse: () => currentTemplates.first,
          );
    final isGenerating = downloadState.status == DownloadStatus.generating;
    final isBusy = isGenerating || _isUploading;
    final canSlide = !templatesAsync.isLoading && currentTemplate != null;
    final reduceMotion = MediaQuery.of(context).disableAnimations;

    final sessionDeviceLimited = ref.watch(deviceLimitReachedProvider);
    String? subLabel;
    if (currentTemplate != null) {
      if (currentTemplate.isSubscribed) {
        subLabel = l10n.templateProExportSubLabel;
      } else if (currentTemplate.deviceLimitReached || sessionDeviceLimited) {
        subLabel = l10n.deviceQuotaExhaustedSubLabel;
      } else {
        final maxFree = currentTemplate.maxFreeGenerations;
        final left = (maxFree - currentTemplate.currentUsage).clamp(0, maxFree);
        subLabel = l10n.freeExportsLeft(left);
      }
    }

    return SwipeToConfirmButton(
      isLoading: isBusy,
      onConfirm: canSlide ? _handleDownload : null,
      child: isBusy
          ? Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CupertinoActivityIndicator(
                  radius: 10,
                  animating: !reduceMotion,
                  color: CleverColors.surfaceInverse,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: CleverLotteryText(
                    messages: isGenerating
                        ? [
                            l10n.generatingPdfBadge.toLowerCase(),
                            l10n.processingData.toLowerCase(),
                            l10n.finalizingPdf.toLowerCase(),
                          ]
                        : [l10n.processingData.toLowerCase()],
                    enabled: !reduceMotion,
                    slotHeight: 24,
                    style: GoogleFonts.inter(
                      fontSize: 13.5,
                      height: 18 / 13.5,
                      fontWeight: FontWeight.w600,
                      color: CleverColors.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: 20),
              ],
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  l10n.slideToExport,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    height: 18 / 14,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.2,
                    color: CleverColors.textPrimary,
                  ),
                ),
                if (subLabel != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      height: 14 / 11,
                      fontWeight: FontWeight.w500,
                      color: CleverColors.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
    );
  }
}
