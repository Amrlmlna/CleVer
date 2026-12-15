import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:posthog_flutter/posthog_flutter.dart';

class AnalyticsService {
  static final AnalyticsService _instance = AnalyticsService._internal();

  factory AnalyticsService() {
    return _instance;
  }

  AnalyticsService._internal() : _capture = _sendToPostHog;

  static Future<void> _sendToPostHog(
    String name,
    Map<String, Object> fields,
  ) async {
    await Posthog().capture(eventName: name, properties: fields);
  }

  /// Isolated capture sink for tests. Leaves the app singleton untouched.
  AnalyticsService.forTesting(this._capture);

  /// Bind immutable journey IDs to a route, without global mutable state.
  AnalyticsService.scoped(AnalyticsService parent, Map<String, Object> fields)
    : _capture = ((event, properties) =>
          parent.trackEvent(event, properties: {...fields, ...properties}));

  final Future<void> Function(String, Map<String, Object>) _capture;

  Future<void> trackEvent(
    String eventName, {
    Map<String, Object>? properties,
  }) async {
    try {
      // Dashboard filters depend on these keys and their types. Caller
      // properties must never override the runtime reporting context.
      await _capture(eventName, {
        ...?properties,
        'analytics_schema': 2,
        'analytics_environment': kReleaseMode ? 'production' : 'development',
        'app_platform': kIsWeb ? 'web' : defaultTargetPlatform.name,
      });
    } catch (_) {
      debugPrint('Analytics capture failed for $eventName');
    }
  }

  void trackGrowth(String eventName, [Map<String, Object>? properties]) {
    unawaited(trackEvent('growth_$eventName', properties: properties));
  }

  Future<void> identifyUser(
    String userId, {
    Map<String, Object>? userProperties,
  }) async {
    try {
      await Posthog().identify(userId: userId, userProperties: userProperties);
    } catch (_) {
      debugPrint('Analytics identify failed');
    }
  }

  Future<void> reset() async {
    await Posthog().reset();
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
      properties: {'after_downsell': afterDownsell, 'source': source},
    );
  }

  Future<void> trackPaywallRestoreResult({required bool restored}) async {
    await trackEvent(
      'paywall_restore_result',
      properties: {'restored': restored},
    );
  }

  Future<void> trackSpinOffered({required String surface}) async {
    await trackEvent('promo_spin_offered', properties: {'surface': surface});
  }

  Future<void> trackSpinStarted({required String source}) async {
    await trackEvent('promo_spin_started', properties: {'source': source});
  }

  Future<void> trackSpinWon({
    required String offeringId,
    required int discountPercent,
    required String source,
  }) async {
    await trackEvent(
      'promo_spin_won',
      properties: {
        'offering_id': offeringId,
        'discount_percent': discountPercent,
        'source': source,
      },
    );
  }

  Future<void> trackSpinDismissed({required String source}) async {
    await trackEvent('promo_spin_dismissed', properties: {'source': source});
  }

  Future<void> trackPromoExpired({required String surface}) async {
    await trackEvent('promo_expired', properties: {'surface': surface});
  }

  Future<void> trackExportProPromptShown({
    required String state,
    required String surface,
    int? remainingCount,
  }) async {
    await trackEvent(
      'export_pro_prompt_shown',
      properties: {
        'state': state,
        'surface': surface,
        if (remainingCount != null) 'remaining_count': remainingCount,
      },
    );
  }

  Future<void> trackExportProPromptCtaTapped({
    required String state,
    required String surface,
    int? remainingCount,
  }) async {
    await trackEvent(
      'export_pro_prompt_cta_tapped',
      properties: {
        'state': state,
        'surface': surface,
        if (remainingCount != null) 'remaining_count': remainingCount,
      },
    );
  }

  Future<void> trackExportProPromptDismissed({
    required String state,
    required String surface,
    int? remainingCount,
  }) async {
    await trackEvent(
      'export_pro_prompt_dismissed',
      properties: {
        'state': state,
        'surface': surface,
        if (remainingCount != null) 'remaining_count': remainingCount,
      },
    );
  }

  Future<void> trackHomepageViewed({bool isNewUserFlow = false}) async {
    await trackEvent(
      'homepage_viewed',
      properties: {'is_new_user_flow': isNewUserFlow},
    );
  }

  Future<void> trackRecentPdfCardTapped() async {
    await trackEvent('recent_pdf_card_tapped');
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
}
