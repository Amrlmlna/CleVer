import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:open_filex/open_filex.dart';

import '../../../core/services/ad_service.dart';
import '../../../core/services/app_update_service.dart';
import '../../../core/services/notification_service.dart';
import '../../../core/providers/notification_provider.dart';
import '../../../domain/entities/notification_entity.dart';
import '../../../core/services/analytics_service.dart';
import '../../../core/services/pdf_export_service.dart';
import '../../../core/services/review_service.dart';
import '../../auth/providers/auth_state_provider.dart';
import '../../home/providers/paywall_provider.dart';
import '../../home/providers/review_check_provider.dart';
import '../../paywall/models/paywall_models.dart';
import '../../paywall/widgets/export_pro_prompt_dialog.dart';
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
      'uid': ref.read(authStateProvider).value?.uid,
      'sourceDraftId': creationState.currentDraftId,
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
    String? attemptId,
    required String styleId,
    String? locale,
    bool usePhoto = false,
    void Function(bool fromCache)? onSuccess,
  }) async {
    final analytics = AnalyticsService();
    final exportAttemptId = attemptId ?? const Uuid().v4();
    void exportEvent(String event, Map<String, Object> properties) {
      analytics.trackGrowth(event, {
        ...properties,
        'attempt_id': exportAttemptId,
        'template_id': styleId,
      });
    }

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
        exportEvent('ad_bypassed', {'outcome': 'cached_pdf'});
        await OpenFilex.open(path);
        exportEvent('pdf_reopened', {'path': 'cache'});
        onSuccess?.call(true);
        return;
      }
    }

    final templates = ref.read(templatesProvider).value ?? [];
    if (templates.isEmpty) {
      exportEvent('export_blocked', {'reason': 'templates_unavailable'});
      return;
    }
    final template = templates.firstWhere(
      (t) => t.id == styleId,
      orElse: () => templates.first,
    );

    final adService = ref.read(adServiceProvider);
    final creationState = ref.read(cvCreationProvider);

    if (creationState.userProfile == null) {
      exportEvent('export_blocked', {'reason': 'missing_profile'});
      return;
    }

    final cvId = const Uuid().v4();
    final cvData = CVData(
      id: cvId,
      userProfile: creationState.userProfile!,
      summary: creationState.summary ?? '',
      styleId: styleId,
      createdAt: DateTime.now(),
      jobTitle: creationState.jobInput?.jobTitle ?? 'Untitled CV',
      company: creationState.jobInput?.company,
      jobDescription: creationState.jobInput?.jobDescription ?? '',
    );
    final photoUrl = ref
        .read(profileControllerProvider)
        .currentProfile
        .photoUrl;

    try {
      await ref.read(draftsProvider.notifier).saveFromState(creationState);
      if (ref.read(draftsProvider).hasError) {
        throw ref.read(draftsProvider).error!;
      }
    } catch (_) {
      exportEvent('export_failed', {'reason': 'draft_save'});
      rethrow;
    }

    final sourceDraftId =
        creationState.currentDraftId ??
        ref.read(cvCreationProvider).currentDraftId;
    final savedCacheKey = _buildCacheKey(
      styleId,
      effectiveLocale,
      usePhoto: usePhoto,
    );

    Future<void> runExport(String accessPath) async {
      if (!context.mounted) {
        exportEvent('export_blocked', {'reason': 'navigation_ended'});
        return;
      }
      if (accessPath != 'free') {
        exportEvent('ad_bypassed', {'outcome': accessPath});
      }
      exportEvent('export_generation_started', {'path': accessPath});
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
        if (!context.mounted) {
          exportEvent('export_blocked', {'reason': 'navigation_ended'});
          return;
        }
        final remaining = result.remainingFreeExports;
        if (remaining != null && !result.fromCache) {
          final quota = {
            'attempt_id': exportAttemptId,
            'remaining_count': remaining,
            'monetization_version': 2,
          };
          analytics.trackEvent('free_quota_consumed', properties: quota);
          if (remaining == 0)
            analytics.trackEvent('free_quota_exhausted', properties: quota);
        }
        final path = await _processResult(
          context,
          result,
          cvData,
          styleId,
          effectiveLocale,
          exportAttemptId,
          accessPath,
          onSuccess,
          sourceDraftId,
        );
        _localCache[savedCacheKey] = path;
      } catch (e) {
        final reason = e is DataError
            ? e.code ?? 'generation_error'
            : 'generation_error';
        final blocked =
            reason == 'DEVICE_LIMIT_REACHED' || reason == 'PAYMENT_REQUIRED';
        exportEvent(blocked ? 'export_blocked' : 'export_failed', {
          'reason': reason,
        });
        if (!context.mounted) return;
        await _handleError(
          context,
          e,
          styleId,
          attemptId: exportAttemptId,
          onPurchased: accessPath == 'paid_after_paywall'
              ? null
              : () => runExport('paid_after_paywall'),
        );
      } finally {
        if (state.status == DownloadStatus.generating) {
          state = state.copyWith(status: DownloadStatus.idle);
        }
      }
    }

    if (!context.mounted) return;
    final isDeviceBlocked =
        !template.isSubscribed &&
        (template.deviceLimitReached || ref.read(deviceLimitReachedProvider));
    if (template.isSubscribed ||
        (template.hasFreeGeneration && !isDeviceBlocked)) {
      if (template.isSubscribed) {
        // Subscribers: Generate directly (No ads)
        await runExport('paid');
      } else {
        // Free exports require completing the ad when one is shown; ad load or
        // show failures fail open inside AdService.showForExport.
        if (!context.mounted) return;
        final allowed = await adService.showForExport(
          context,
          attemptId: exportAttemptId,
        );
        if (!allowed) {
          exportEvent('export_blocked', {'reason': 'ad_dismissed'});
          if (context.mounted) {
            CustomSnackBar.showWarning(
              context,
              AppLocalizations.of(context)!.adDismissedExportCancelled,
            );
          }
          return;
        }
        await Future.delayed(const Duration(milliseconds: 300));
        await runExport('free');
      }
    } else {
      final attribution = ExportProPromptDialog.attribution(exportAttemptId);
      final action = await ExportProPromptDialog.show(
        context,
        attribution: attribution,
        state: isDeviceBlocked
            ? const ExportPromptState.deviceLimit()
            : const ExportPromptState.exhausted(),
        surface: 'template_preview',
      );
      if ((action != ExportPromptAction.seeProPlans &&
              action != ExportPromptAction.openSpin) ||
          !context.mounted) {
        exportEvent('export_blocked', {
          'reason': isDeviceBlocked
              ? 'device_limit_reached'
              : 'template_locked',
        });
        return;
      }

      final purchased = await ref.read(paywallPresenterProvider)(
        context,
        source: isDeviceBlocked
            ? PaywallSource.exportLimit402
            : PaywallSource.templateLocked,
        templateId: styleId,
        attribution: attribution,
        openSpinImmediately: action == ExportPromptAction.openSpin,
      );
      if (purchased) {
        ref.read(deviceLimitReachedProvider.notifier).clear();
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
          await runExport('paid_after_paywall');
        } else {
          exportEvent('export_blocked', {'reason': 'template_still_locked'});
        }
      } else {
        exportEvent('export_blocked', {
          'reason': isDeviceBlocked
              ? 'device_limit_reached'
              : 'template_locked',
        });
      }
    }
  }

  Future<String> _processResult(
    BuildContext context,
    PDFGenerationResult result,
    CVData cvData,
    String styleId,
    String locale,
    String attemptId,
    String accessPath,
    void Function(bool fromCache)? onSuccess,
    String? sourceDraftId,
  ) async {
    final completedCV = await PDFExportService.finalizeExport(
      pdfBytes: result.bytes,
      cvId: cvData.id,
      jobTitle: cvData.jobTitle,
      company: cvData.company,
      sourceDraftId: sourceDraftId,
      styleId: styleId,
      remotePdfUrl: result.pdfUrl,
      remotePath: result.remotePath,
    );

    await ref.read(completedCVProvider.notifier).addCompletedCV(completedCV);
    AnalyticsService().trackGrowth('pdf_saved', {
      'attempt_id': attemptId,
      'template_id': styleId,
      'content_locale': locale,
      'path': accessPath,
    });
    final accountId = ref.read(authStateProvider).value?.uid;
    if (accountId != null &&
        await ReviewService().reserveFirstPdfFeedback(accountId)) {
      ref.read(firstPdfFeedbackProvider.notifier).state = (
        accountId: accountId,
        attemptId: attemptId,
      );
      AnalyticsService().trackGrowth('first_pdf_feedback_eligible', {
        'attempt_id': attemptId,
      });
    }
    ref.invalidate(templatesProvider);
    state = state.copyWith(status: DownloadStatus.success);

    if (context.mounted) {
      final l10n = AppLocalizations.of(context)!;
      ref
          .read(notificationProvider.notifier)
          .addNotification(
            NotificationEntity(
              id: completedCV.id,
              title: l10n.cvGeneratedSuccess,
              body: l10n.cvReadyMessage(cvData.jobTitle),
              timestamp: completedCV.generatedAt,
              payload: '{"route":"/drafts"}',
            ),
          );
      NotificationService.showSimpleNotification(
        title: l10n.cvGeneratedSuccess,
        body: l10n.cvReadyMessage(cvData.jobTitle),
        payload: {'route': '/drafts', 'type': 'cv_export'},
      );
    }

    await OpenFilex.open(completedCV.pdfPath);
    onSuccess?.call(result.fromCache);

    Future.delayed(const Duration(seconds: 1), () {
      if (state.status == DownloadStatus.success) {
        state = state.copyWith(status: DownloadStatus.idle);
      }
    });

    return completedCV.pdfPath;
  }

  Future<void> _handleError(
    BuildContext context,
    dynamic e,
    String styleId, {
    required String attemptId,
    Future<void> Function()? onPurchased,
  }) async {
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

        if (isDeviceAbuse) {
          ref.read(deviceLimitReachedProvider.notifier).markReached();
        }

        if (!context.mounted) return;
        final attribution = ExportProPromptDialog.attribution(attemptId);
        final action = await ExportProPromptDialog.show(
          context,
          attribution: attribution,
          state: isDeviceAbuse
              ? const ExportPromptState.deviceLimit()
              : const ExportPromptState.exhausted(),
          surface: 'template_preview',
        );
        if ((action != ExportPromptAction.seeProPlans &&
                action != ExportPromptAction.openSpin) ||
            !context.mounted) {
          return;
        }

        final purchased = await ref.read(paywallPresenterProvider)(
          context,
          source: PaywallSource.exportLimit402,
          templateId: styleId,
          attribution: attribution,
          openSpinImmediately: action == ExportPromptAction.openSpin,
        );
        if (purchased) {
          ref.read(deviceLimitReachedProvider.notifier).clear();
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
          if (refreshed != null &&
              refreshed.isSubscribed &&
              context.mounted &&
              onPurchased != null) {
            await onPurchased();
          }
        }
        return;
      }
    }

    // Detect update-required gate for un-updated clients on free exports
    if (e is DataError &&
        (e.statusCode == 426 || e.code == 'UPDATE_REQUIRED')) {
      state = state.copyWith(
        status: DownloadStatus.error,
        errorMessage: e.message,
      );
      if (context.mounted) {
        CustomSnackBar.showError(context, e.message);
      }
      unawaited(AppUpdateService().checkForUpdate());
      return;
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
