import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:open_filex/open_filex.dart';

import '../../../core/services/ad_service.dart';
import '../../../core/services/notification_service.dart';
import '../../../core/services/analytics_service.dart';
import '../../../core/services/pdf_export_service.dart';
import '../../../core/services/payment_service.dart';
import '../../paywall/models/paywall_models.dart';
import '../../../core/utils/custom_snackbar.dart';
import '../../../data/utils/data_error_mapper.dart';
import '../../../domain/entities/cv_data.dart';
import '../../cv/providers/cv_generation_provider.dart';
import '../../profile/providers/profile_provider.dart';
import '../../drafts/providers/draft_provider.dart';
import '../../drafts/providers/completed_cv_provider.dart';
import '../../templates/providers/template_provider.dart';
import 'package:clever/l10n/generated/app_localizations.dart';
import '../../../../core/providers/locale_provider.dart';
import '../../../domain/entities/pdf_generation_result.dart';

enum DownloadStatus { idle, loading, generating, success, error }

class CVDownloadState {
  final DownloadStatus status;
  final String? errorMessage;

  const CVDownloadState({this.status = DownloadStatus.idle, this.errorMessage});

  CVDownloadState copyWith({DownloadStatus? status, String? errorMessage}) {
    return CVDownloadState(
      status: status ?? this.status,
      errorMessage: errorMessage,
    );
  }
}

class CVDownloadNotifier extends Notifier<CVDownloadState> {
  final Map<String, String> _localCache = {};

  @override
  CVDownloadState build() {
    return const CVDownloadState();
  }

  String _buildCacheKey(
    String styleId,
    String locale, {
    bool usePhoto = false,
  }) {
    final creationState = ref.read(cvCreationProvider);
    final photoUrl = ref
        .read(profileControllerProvider)
        .currentProfile
        .photoUrl;

    final payload = {
      'cvData': {
        ...?creationState.userProfile?.toJson(),
        'summary': creationState.summary,
        'jobTitle': creationState.jobInput?.jobTitle,
        'jobDescription': creationState.jobInput?.jobDescription,
        'styleId': styleId,
        'jobInput': creationState.jobInput?.toJson(),
      },
      'templateId': styleId,
      'locale': locale,
      'usePhoto': usePhoto,
      if (usePhoto && photoUrl != null) 'photoUrl': photoUrl,
    };
    final raw = jsonEncode(payload);
    return md5.convert(utf8.encode(raw)).toString();
  }

  Future<void> attemptDownload({
    required BuildContext context,
    required String styleId,
    String? locale,
    bool usePhoto = false,
    VoidCallback? onSuccess,
  }) async {
    final effectiveLocale =
        locale ?? ref.read(localeNotifierProvider).languageCode;
    final cacheKey = _buildCacheKey(
      styleId,
      effectiveLocale,
      usePhoto: usePhoto,
    );

    if (_localCache.containsKey(cacheKey)) {
      final path = _localCache[cacheKey]!;
      if (await File(path).exists()) {
        await OpenFilex.open(path);
        if (onSuccess != null) onSuccess();
        return;
      }
    }

    final templates = ref.read(templatesProvider).value ?? [];
    if (templates.isEmpty) return;
    final template = templates.firstWhere(
      (t) => t.id == styleId,
      orElse: () => templates.first,
    );

    final adService = ref.read(adServiceProvider);
    final creationState = ref.read(cvCreationProvider);

    if (creationState.userProfile == null) return;

    final cvId = const Uuid().v4();
    final cvData = CVData(
      id: cvId,
      userProfile: creationState.userProfile!,
      summary: creationState.summary ?? '',
      styleId: styleId,
      createdAt: DateTime.now(),
      jobTitle: creationState.jobInput?.jobTitle ?? 'Untitled CV',
      jobDescription: creationState.jobInput?.jobDescription ?? '',
    );
    final photoUrl = ref
        .read(profileControllerProvider)
        .currentProfile
        .photoUrl;

    await ref.read(draftsProvider.notifier).saveFromState(creationState);

    Future<void> runExport() async {
      if (!context.mounted) return;
      state = state.copyWith(status: DownloadStatus.generating);
      try {
        final result = await ref
            .read(cvRepositoryProvider)
            .downloadPDF(
              cvData: cvData,
              templateId: styleId,
              locale: effectiveLocale,
              usePhoto: usePhoto,
              photoUrl: photoUrl,
            );
        if (!context.mounted) return;
        final path = await _processResult(
          context,
          result,
          cvData,
          styleId,
          effectiveLocale,
          onSuccess,
        );
        _localCache[cacheKey] = path;
      } catch (e) {
        if (!context.mounted) return;
        _handleError(context, e, effectiveLocale, styleId);
      } finally {
        if (state.status == DownloadStatus.generating) {
          state = state.copyWith(status: DownloadStatus.idle);
        }
      }
    }

    if (!context.mounted) return;
    if (template.isSubscribed || template.hasFreeGeneration) {
      if (template.isSubscribed) {
        // Subscribers: Generate directly (No ads)
        await runExport();
      } else {
        // Free Users: Show Mandatory Ad BEFORE triggering backend charge/PDF export
        if (!context.mounted) return;
        await adService.showInterstitialAd(
          context,
          onAdClosed: () async {
            await Future.delayed(const Duration(milliseconds: 300));
            if (context.mounted) {
              await runExport();
            }
          },
        );
      }
    } else {
      final purchased = await PaymentService.presentPaywall(
        context,
        source: PaywallSource.templateLocked,
        templateId: styleId,
      );
      if (purchased) {
        final refreshedTemplates = await refreshTemplatesAfterPurchase(
          invalidate: () => ref.invalidate(templatesProvider),
          readFuture: () => ref.read(templatesProvider.future),
        );
        final refreshed = refreshedTemplates.isEmpty
            ? null
            : refreshedTemplates.firstWhere(
                (t) => t.id == styleId,
                orElse: () => refreshedTemplates.first,
              );
        if (refreshed != null && refreshed.isSubscribed && context.mounted) {
          await runExport();
        }
      }
    }
  }

  Future<String> _processResult(
    BuildContext context,
    PDFGenerationResult result,
    CVData cvData,
    String styleId,
    String locale,
    VoidCallback? onSuccess,
  ) async {
    final completedCV = await PDFExportService.finalizeExport(
      pdfBytes: result.bytes,
      cvId: cvData.id,
      jobTitle: cvData.jobTitle,
      styleId: styleId,
      remotePdfUrl: result.pdfUrl,
      remotePath: result.remotePath,
    );

    AnalyticsService().trackCvExportSucceeded(
      templateId: styleId,
      locale: locale,
    );

    await ref.read(completedCVProvider.notifier).addCompletedCV(completedCV);
    ref.invalidate(templatesProvider);
    state = state.copyWith(status: DownloadStatus.success);

    if (context.mounted) {
      NotificationService.showSimpleNotification(
        title: AppLocalizations.of(context)!.cvGeneratedSuccess,
        body: AppLocalizations.of(context)!.cvReadyMessage(cvData.jobTitle),
        payload: {'route': '/drafts'},
      );
    }

    await OpenFilex.open(completedCV.pdfPath);
    if (onSuccess != null) onSuccess();

    Future.delayed(const Duration(seconds: 1), () {
      if (state.status == DownloadStatus.success) {
        state = state.copyWith(status: DownloadStatus.idle);
      }
    });

    return completedCV.pdfPath;
  }

  void _handleError(
    BuildContext context,
    dynamic e,
    String locale,
    String styleId,
  ) {
    AnalyticsService().trackEvent(
      'cv_generation_failed',
      properties: {
        'template_id': styleId,
        'error': e.toString(),
        'locale': locale,
      },
    );

    // Detect paywall-triggering errors from the backend (402 responses)
    if (e is DataError && e.statusCode == 402) {
      final code = e.code;
      final isDeviceAbuse = code == 'DEVICE_LIMIT_REACHED';
      final isUsageExhausted = code == 'PAYMENT_REQUIRED';

      if (isDeviceAbuse || isUsageExhausted) {
        state = state.copyWith(
          status: DownloadStatus.error,
          errorMessage: e.message,
        );

        if (context.mounted) {
          // Show a contextual warning snackbar first
          CustomSnackBar.showWarning(
            context,
            isDeviceAbuse
                ? AppLocalizations.of(context)!.deviceLimitReached
                : AppLocalizations.of(context)!.freeExportsLeft(0),
          );

          // Then present the paywall so they can upgrade
          Future.delayed(const Duration(milliseconds: 500), () async {
            if (context.mounted) {
              final purchased = await PaymentService.presentPaywall(
                context,
                source: PaywallSource.exportLimit402,
                templateId: styleId,
              );
              if (purchased) {
                await refreshTemplatesAfterPurchase(
                  invalidate: () => ref.invalidate(templatesProvider),
                  readFuture: () => ref.read(templatesProvider.future),
                );
              }
            }
          });
        }
        return;
      }
    }

    // Generic fallback for all other errors
    state = state.copyWith(
      status: DownloadStatus.error,
      errorMessage: e.toString(),
    );
    if (context.mounted) {
      CustomSnackBar.showError(context, e.toString());
    }
  }
}

final cvDownloadProvider =
    NotifierProvider<CVDownloadNotifier, CVDownloadState>(
      CVDownloadNotifier.new,
    );
