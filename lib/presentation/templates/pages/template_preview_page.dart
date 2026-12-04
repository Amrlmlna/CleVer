import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../cv/providers/cv_generation_provider.dart';
import '../../cv/providers/cv_download_provider.dart';
import '../providers/template_provider.dart';
import '../../profile/providers/profile_provider.dart';
import '../../../core/providers/locale_provider.dart';
import '../../../../core/services/payment_service.dart';
import '../../paywall/models/paywall_models.dart';
import '../../../../core/services/analytics_service.dart';
import '../../auth/utils/auth_guard.dart';
import '../../home/providers/paywall_provider.dart';
import '../../home/providers/review_check_provider.dart';
import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:go_router/go_router.dart';
import '../../../core/router/app_routes.dart';

import '../widgets/template_carousel_preview.dart';
import '../widgets/photo_toggle_settings.dart';
import '../widgets/photo_required_bottom_sheet.dart';
import '../../../../core/utils/image_normalizer.dart';
import '../../../../core/utils/custom_snackbar.dart';
import '../../../../core/services/storage_service.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_micro_interactions/flutter_micro_interactions.dart';
import '../../common/widgets/swipe_to_confirm_button.dart';

class TemplatePreviewPage extends ConsumerStatefulWidget {
  const TemplatePreviewPage({super.key});

  @override
  ConsumerState<TemplatePreviewPage> createState() =>
      _TemplatePreviewPageState();
}

class _TemplatePreviewPageState extends ConsumerState<TemplatePreviewPage> {
  bool _usePhoto = true;
  bool _isUploading = false;
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.85);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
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

        if (result == null) return; // dismissed

        if (result == 'upload') {
          await _pickAndUploadPhoto();
          final newPhotoUrl = ref
              .read(profileControllerProvider)
              .currentProfile
              .photoUrl;
          if (newPhotoUrl == null || newPhotoUrl.isEmpty)
            return; // cancelled or failed
        } else if (result == 'switch') {
          setState(() => _usePhoto = false);
          if (template.previewUrls.length > 1) {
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
        ))
          return;

        AnalyticsService().trackPaywallViewed(
          templateId: template.id,
          source: 'pdf_download_attempt',
        );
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
          styleId: selectedStyleId,
          locale: effectiveLocale,
          usePhoto: _usePhoto,
          onSuccess: () async {
            if (mounted) {
              if (!template.isSubscribed) {
                ref.read(pendingPaywallProvider.notifier).state = true;
              }

              final prefs = await SharedPreferences.getInstance();
              await prefs.setBool('has_generated_at_least_one_cv', true);

              ref.read(reviewCheckProvider.notifier).state++;

              if (mounted) {
                context.go(AppRoutes.home);
              }
            }
          },
        );
  }

  @override
  Widget build(BuildContext context) {
    final templatesAsync = ref.watch(templatesProvider);
    final creationState = ref.watch(cvCreationProvider);
    final downloadState = ref.watch(cvDownloadProvider);

    AnalyticsService().trackMomentumStep(
      'template_preview',
      properties: {'template_id': creationState.selectedStyle},
    );

    final photoUrl = ref
        .watch(profileControllerProvider)
        .currentProfile
        .photoUrl;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.previewCV),
        centerTitle: true,
      ),
      body: templatesAsync.when(
        data: (templates) {
          final template = templates.firstWhere(
            (t) => t.id == creationState.selectedStyle,
            orElse: () => templates.isNotEmpty
                ? templates.first
                : throw Exception('No template selected'),
          );

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TemplateCarouselPreview(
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
                const SizedBox(height: 32),

                Text(
                  template.name,
                  style: textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                    letterSpacing: -1.0,
                    color: colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  template.description,
                  style: textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    height: 1.5,
                  ),
                ),
                if (template.tags.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: template.tags
                        .map(
                          (tag) => Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: colorScheme.onSurface.withValues(
                                alpha: 0.04,
                              ),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: colorScheme.outlineVariant.withValues(
                                  alpha: 0.5,
                                ),
                              ),
                            ),
                            child: Text(
                              tag.toUpperCase(),
                              style: textTheme.labelSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.0,
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ],
                const SizedBox(height: 32),

                if (template.supportsPhoto) ...[
                  Text(
                    AppLocalizations.of(context)!.photoSettings,
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 16),
                  PhotoToggleSettings(
                    photoUrl: photoUrl,
                    usePhoto: _usePhoto,
                    onUploadingChanged: (val) =>
                        setState(() => _isUploading = val),
                    onToggleChanged: (val) {
                      setState(() => _usePhoto = val);
                      if (template.supportsPhoto &&
                          template.previewUrls.length > 1) {
                        _pageController.animateToPage(
                          val ? 1 : 0,
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        );
                      }
                    },
                  ),
                ],
                const SizedBox(height: 100),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 48, color: colorScheme.error),
              const SizedBox(height: 16),
              Text(
                AppLocalizations.of(context)!.templateLoadError(err.toString()),
              ),
              ElevatedButton(
                onPressed: () => ref.refresh(templatesProvider),
                child: Text(AppLocalizations.of(context)!.retry),
              ),
            ],
          ),
        ),
      ),
      bottomSheet: _buildDownloadBottomSheet(context, downloadState),
    );
  }

  Widget _buildDownloadBottomSheet(
    BuildContext context,
    dynamic downloadState,
  ) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: 0.1),
            offset: const Offset(0, -4),
            blurRadius: 10,
          ),
        ],
      ),
      child: SafeArea(
        child: SizedBox(
          width: double.infinity,
          height: 56,
          child: SwipeToConfirmButton(
            isLoading:
                downloadState.status == DownloadStatus.generating ||
                _isUploading,
            onConfirm: _handleDownload,
            child: downloadState.status == DownloadStatus.generating
                ? TypewriterText(
                    strings: [
                      AppLocalizations.of(
                        context,
                      )!.generatingPdfBadge.toUpperCase(),
                      AppLocalizations.of(
                        context,
                      )!.processingData.toUpperCase(),
                      AppLocalizations.of(context)!.finalizingPdf.toUpperCase(),
                    ],
                    style: textTheme.labelLarge?.copyWith(
                      color: colorScheme.onSurface,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 2.0,
                      fontSize: 13,
                    ),
                  )
                : Builder(
                    builder: (context) {
                      final currentTemplates =
                          ref.watch(templatesProvider).valueOrNull ?? [];
                      if (currentTemplates.isEmpty) {
                        return Text(
                          AppLocalizations.of(context)!.exportPdf.toUpperCase(),
                          style: textTheme.labelLarge?.copyWith(
                            color: colorScheme.onSurface,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 2.0,
                            fontSize: 13,
                          ),
                        );
                      }
                      final currentTemplate = currentTemplates.firstWhere(
                        (t) =>
                            t.id == ref.watch(cvCreationProvider).selectedStyle,
                        orElse: () => currentTemplates.first,
                      );

                      return Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                currentTemplate.hasFreeGeneration
                                    ? AppLocalizations.of(
                                        context,
                                      )!.generateCvFree.toUpperCase()
                                    : AppLocalizations.of(
                                        context,
                                      )!.exportPdf.toUpperCase(),
                                style: textTheme.labelLarge?.copyWith(
                                  color: colorScheme.onSurface,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 2.0,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: colorScheme.onSurface.withValues(
                                    alpha: 0.05,
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  currentTemplate.hasFreeGeneration
                                      ? AppLocalizations.of(
                                          context,
                                        )!.free.toUpperCase()
                                      : AppLocalizations.of(
                                          context,
                                        )!.jobHunterPass.toUpperCase(),
                                  style: textTheme.labelSmall?.copyWith(
                                    color: currentTemplate.hasFreeGeneration
                                        ? colorScheme.onSurfaceVariant
                                        : Colors.greenAccent,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1.0,
                                    fontSize: 11,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (currentTemplate.hasFreeGeneration)
                            Padding(
                              padding: const EdgeInsets.only(top: 2.0),
                              child: Text(
                                AppLocalizations.of(context)!.freeExportsLeft(
                                  2 - currentTemplate.currentUsage,
                                ),
                                style: textTheme.labelSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: colorScheme.onSurfaceVariant,
                                  letterSpacing: 0.5,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
          ),
        ),
      ),
    );
  }
}
