import 'package:posthog_flutter/posthog_flutter.dart';
import 'package:flutter/foundation.dart';

class AnalyticsService {
  static final AnalyticsService _instance = AnalyticsService._internal();

  factory AnalyticsService() {
    return _instance;
  }

  AnalyticsService._internal();

  Future<void> trackEvent(
    String eventName, {
    Map<String, Object>? properties,
  }) async {
    debugPrint('📊 Analytics: Tracking $eventName with $properties');
    await Posthog().capture(eventName: eventName, properties: properties);
  }

  Future<void> identifyUser(
    String userId, {
    Map<String, Object>? userProperties,
  }) async {
    await Posthog().identify(userId: userId, userProperties: userProperties);
  }

  Future<void> reset() async {
    await Posthog().reset();
  }

  // MARK: - Granular Analytics

  Future<void> trackOnboardingStep(String phase, int stepIndex) async {
    await trackEvent(
      'onboarding_${phase}_step_viewed',
      properties: {'phase': phase, 'step_index': stepIndex},
    );
  }

  Future<void> trackAuthGuardViewed({String? feature}) async {
    await trackEvent(
      'auth_guard_viewed',
      properties: {if (feature != null) 'feature': feature},
    );
  }

  Future<void> trackAuthGuardInteraction(
    String action, {
    String? feature,
    String? method,
  }) async {
    await trackEvent(
      'auth_guard_interaction',
      properties: {
        'action': action,
        if (feature != null) 'feature': feature,
        if (method != null) 'method': method,
      },
    );
  }

  Future<void> trackPaywallViewed({String? templateId, String? source}) async {
    await trackEvent(
      'paywall_viewed_post_generation',
      properties: {
        if (templateId != null) 'template_id': templateId,
        if (source != null) 'source': source,
      },
    );
  }

  Future<void> trackPaywallInteraction(
    String action, {
    String? templateId,
    String? packageId,
  }) async {
    await trackEvent(
      'paywall_interaction',
      properties: {
        'action': action,
        if (templateId != null) 'template_id': templateId,
        if (packageId != null) 'package_id': packageId,
      },
    );
  }

  Future<void> trackPaywallOpened({
    required String source,
    String? templateId,
    String? offeringId,
    required String defaultTier,
  }) async {
    await trackEvent(
      'paywall_opened',
      properties: {
        'source': source,
        if (templateId != null) 'template_id': templateId,
        if (offeringId != null) 'offering_id': offeringId,
        'default_tier': defaultTier,
      },
    );
  }

  Future<void> trackPaywallPlanToggled({
    required String tier,
    required String source,
  }) async {
    await trackEvent(
      'paywall_plan_toggled',
      properties: {'tier': tier, 'source': source},
    );
  }

  Future<void> trackPaywallPurchaseTapped({
    required String packageId,
    required String productId,
    required bool fromDownsell,
  }) async {
    await trackEvent(
      'paywall_purchase_tapped',
      properties: {
        'package_id': packageId,
        'product_id': productId,
        'from_downsell': fromDownsell,
      },
    );
  }

  Future<void> trackPaywallDownsellShown({
    required String source,
    String? offeringId,
  }) async {
    await trackEvent(
      'paywall_downsell_shown',
      properties: {
        'source': source,
        if (offeringId != null) 'offering_id': offeringId,
      },
    );
  }

  Future<void> trackPaywallDismissed({
    required bool afterDownsell,
    required String source,
  }) async {
    await trackEvent(
      'paywall_dismissed',
      properties: {
        'after_downsell': afterDownsell,
        'source': source,
      },
    );
  }

  Future<void> trackPaywallRestoreResult({required bool restored}) async {
    await trackEvent(
      'paywall_restore_result',
      properties: {'restored': restored},
    );
  }

  Future<void> trackReviewInteraction(String choice) async {
    await trackEvent(
      'review_prompt_interaction',
      properties: {'choice': choice},
    );
  }

  // MARK: - Momentum Flow

  Future<void> trackMomentumStep(
    String stepName, {
    Map<String, Object>? properties,
  }) async {
    await trackEvent(
      'momentum_step_viewed',
      properties: {'momentum_step': stepName, ...?properties},
    );
  }

  Future<void> trackCvExportStarted({required String templateId}) async {
    await trackEvent(
      'cv_export_started',
      properties: {'template_id': templateId},
    );
  }

  Future<void> trackHomepageViewed({bool isNewUserFlow = false}) async {
    await trackEvent(
      'homepage_viewed',
      properties: {'is_new_user_flow': isNewUserFlow},
    );
  }

  Future<void> trackRecentPdfCardTapped({required String cvId}) async {
    await trackEvent(
      'recent_pdf_card_tapped',
      properties: {'cv_id': cvId},
    );
  }

  Future<void> trackRecentPdfViewAll() async {
    await trackEvent('recent_pdf_view_all');
  }

  Future<void> trackProfileSettingsOpened() async {
    await trackEvent('profile_settings_opened');
  }

  Future<void> trackTutorialViewed(String target) async {
    await trackEvent(
      'homepage_tutorial_viewed',
      properties: {'tip_target': target},
    );
  }

  Future<void> trackDraftDeleted(String draftId) async {
    await trackEvent('draft_deleted', properties: {'draft_id': draftId});
  }

  Future<void> trackFolderDeleted(String jobTitle, int count) async {
    await trackEvent(
      'folder_deleted',
      properties: {'job_title': jobTitle, 'draft_count': count},
    );
  }

  // MARK: - Create CV Flow

  Future<void> trackCvTailorStarted() async {
    await trackEvent('cv_tailor_started');
  }

  Future<void> trackCvTailorSucceeded() async {
    await trackEvent('cv_tailor_succeeded');
  }

  Future<void> trackCvTailorFailed({required String reason}) async {
    await trackEvent('cv_tailor_failed', properties: {'reason': reason});
  }

  Future<void> trackTailoringCancelled() async {
    await trackEvent('tailoring_cancelled');
  }

  Future<void> trackAnalysisSheetShown({required bool staged}) async {
    await trackEvent('analysis_sheet_shown', properties: {'staged': staged});
  }

  Future<void> trackAnalysisAcknowledged() async {
    await trackEvent('analysis_acknowledged');
  }

  Future<void> trackAnalysisSkipped() async {
    await trackEvent('analysis_skipped');
  }

  Future<void> trackAnalysisReopened() async {
    await trackEvent('analysis_reopened');
  }

  Future<void> trackSectionSheetOpened({required String section}) async {
    await trackEvent('section_sheet_opened', properties: {'section': section});
  }

  Future<void> trackCvItemRemoved({required String section}) async {
    await trackEvent('cv_item_removed', properties: {'section': section});
  }

  Future<void> trackCvItemAddedFromBank({
    required String section,
    required int count,
  }) async {
    await trackEvent(
      'cv_item_added_from_bank',
      properties: {'section': section, 'count': count},
    );
  }

  Future<void> trackCvManualItemCreated({required String section}) async {
    await trackEvent(
      'cv_manual_item_created',
      properties: {'section': section},
    );
  }

  /// Sends a dummy event to force PostHog to register property names for suggestions.
  Future<void> debugWarmup() async {
    await trackEvent(
      'analytics_debug_ping',
      properties: {
        'momentum_step': 'warmup',
        'feature': 'warmup',
        'action': 'warmup',
      },
    );
  }
}
