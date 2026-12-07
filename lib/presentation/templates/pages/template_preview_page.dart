import 'dart:io';

import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/services/analytics_service.dart';
import '../../../../core/services/payment_service.dart';
import '../../../../core/services/storage_service.dart';
import '../../../../core/theme/clever/clever_colors.dart';
import '../../../../core/theme/clever/clever_dimensions.dart';
import '../../../../core/utils/custom_snackbar.dart';
import '../../../../core/utils/image_normalizer.dart';
import '../../../core/providers/locale_provider.dart';
import '../../../core/router/app_routes.dart';
import '../../auth/utils/auth_guard.dart';
import '../../common/widgets/clever/clever_button.dart';
import '../../common/widgets/clever/clever_lottery_text.dart';
import '../../common/widgets/clever_page_header.dart';
import '../../common/widgets/swipe_to_confirm_button.dart';
import '../../cv/providers/cv_download_provider.dart';
import '../../cv/providers/cv_generation_provider.dart';
import '../../home/providers/paywall_provider.dart';
import '../../home/providers/review_check_provider.dart';
import '../../paywall/models/paywall_models.dart';
import '../../profile/providers/profile_provider.dart';
import '../providers/template_provider.dart';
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
  bool _didSyncInitialPage = false;
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.80, initialPage: 1);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      AnalyticsService().trackMomentumStep(
        'template_preview',
        properties: {'template_id': ref.read(cvCreationProvider).selectedStyle},
      );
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

  Future<void> _pickAndUploadPhoto() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 85,
    );
    if (image == null) return;

    setState(() => _isUploading = true);
    File? normalizedFile;

    try {
      final userId = FirebaseAuth.instance.currentUser?.uid;
      if (userId == null) return;

      normalizedFile = await ImageNormalizer.cropToSquare(File(image.path));

      final storageService = StorageService();
      final downloadUrl = await storageService.uploadProfilePhoto(
        normalizedFile,
        userId,
      );

      if (downloadUrl != null) {
        ref.read(profileControllerProvider.notifier).updatePhoto(downloadUrl);
        await ref.read(profileControllerProvider.notifier).saveProfile();
        if (mounted) {
          CustomSnackBar.showSuccess(
            context,
            AppLocalizations.of(context)!.photoUpdateSuccess,
          );
        }
      }
    } catch (e) {
      if (mounted) {
        CustomSnackBar.showError(
          context,
          AppLocalizations.of(context)!.photoUpdateError(e.toString()),
        );
      }
    } finally {
      if (normalizedFile != null) {
        try {
          if (await normalizedFile.exists()) {
            await normalizedFile.delete();
          }
        } catch (_) {}
      }
      if (mounted) {
        setState(() => _isUploading = false);
      }
    }
  }

  Future<void> _handleDownload() async {
    final creationState = ref.read(cvCreationProvider);
    final selectedStyleId = creationState.selectedStyle;
    final templates = ref.read(templatesProvider).value ?? [];
    final template = templates.firstWhere(
      (t) => t.id == selectedStyleId,
      orElse: () => templates.first,
    );

    AnalyticsService().trackCvExportStarted(templateId: template.id);

    if (_usePhoto && template.supportsPhoto) {
      final photoUrl = ref
          .read(profileControllerProvider)
          .currentProfile
          .photoUrl;
      final hasPhoto = photoUrl != null && photoUrl.isNotEmpty;

      if (!hasPhoto) {
        if (!mounted) return;
        final result = await PhotoRequiredBottomSheet.show(context);

        if (result == null) return;

        if (result == 'upload') {
          await _pickAndUploadPhoto();
          final newPhotoUrl = ref
              .read(profileControllerProvider)
              .currentProfile
              .photoUrl;
          if (newPhotoUrl == null || newPhotoUrl.isEmpty) {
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

    if (template.isLocked) {
      if (mounted) {
        if (!AuthGuard.check(
          context,
          featureTitle: AppLocalizations.of(context)!.authWallBuyCredits,
          featureDescription: AppLocalizations.of(
            context,
          )!.authWallBuyCreditsDesc,
        )) {
          return;
        }

        final purchased = await PaymentService.presentPaywall(
          context,
          source: PaywallSource.templateLocked,
          templateId: template.id,
        );
        if (purchased) {
          ref.invalidate(templatesProvider);
        }
      }
      return;
    }

    final globalLocale = ref.read(localeNotifierProvider).languageCode;
    final effectiveLocale =
        ref.read(cvCreationProvider).contentLocale ?? globalLocale;

    if (!mounted) return;
    await ref
        .read(cvDownloadProvider.notifier)
        .attemptDownload(
          context: context,
          styleId: template.id,
          locale: effectiveLocale,
          usePhoto: _usePhoto,
          onSuccess: () async {
            if (!mounted) return;
            final container = ProviderScope.containerOf(context, listen: false);

            if (!template.isSubscribed) {
              container.read(pendingPaywallProvider.notifier).state = true;
            }

            final prefs = await SharedPreferences.getInstance();
            await prefs.setBool('has_generated_at_least_one_cv', true);

            if (mounted) {
              context.go(AppRoutes.home);
            }

            WidgetsBinding.instance.addPostFrameCallback((_) {
              container.read(reviewCheckProvider.notifier).state++;
            });
          },
        );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final templatesAsync = ref.watch(templatesProvider);
    final creationState = ref.watch(cvCreationProvider);
    final downloadState = ref.watch(cvDownloadProvider);
    final profile = ref.watch(profileControllerProvider).currentProfile;
    final reduceMotion = MediaQuery.of(context).disableAnimations;

    return Scaffold(
      backgroundColor: CleverColors.bgCanvas,
      body: Column(
        children: [
          CleverPageHeader(title: l10n.previewCV, showBack: true),
          Expanded(
            child: templatesAsync.when(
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
                  padding: const EdgeInsets.fromLTRB(24, 18, 24, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        template.name.toLowerCase(),
                        style: GoogleFonts.inter(
                          fontSize: 22,
                          height: 28 / 22,
                          fontWeight: FontWeight.w600,
                          letterSpacing: -0.5,
                          color: CleverColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        template.description.toLowerCase(),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          height: 19 / 13,
                          fontWeight: FontWeight.w400,
                          color: CleverColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          clipBehavior: Clip.antiAlias,
                          decoration: BoxDecoration(
                            color: CleverColors.surfaceSelected,
                            borderRadius: BorderRadius.circular(28),
                            border: Border.all(
                              color: CleverColors.borderSubtle,
                              width: CleverStrokes.hairline,
                            ),
                          ),
                          child: Column(
                            children: [
                              Expanded(
                                child: TemplateCarouselPreview(
                                  previewUrls: template.previewUrls,
                                  thumbnailUrl: template.thumbnailUrl,
                                  supportsPhoto: template.supportsPhoto,
                                  usePhoto: _usePhoto,
                                  pageController: _pageController,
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
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                  ),
                                  child: PhotoToggleSettings(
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
                                          duration: const Duration(
                                            milliseconds: 300,
                                          ),
                                          curve: Curves.easeInOut,
                                        );
                                      }
                                    },
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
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
          ),
          _buildBottomExportBar(context, downloadState, templatesAsync),
        ],
      ),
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

    String? subLabel;
    if (currentTemplate != null) {
      if (currentTemplate.hasFreeGeneration) {
        final maxFree = currentTemplate.maxFreeGenerations;
        final left = (maxFree - currentTemplate.currentUsage).clamp(0, maxFree);
        subLabel = l10n.freeExportsLeft(left);
      } else if (currentTemplate.isSubscribed) {
        subLabel = l10n.jobHunterPass.toLowerCase();
      }
    }

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 4, 24, 16),
        child: SwipeToConfirmButton(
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
        ),
      ),
    );
  }
}
