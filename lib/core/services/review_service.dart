import 'package:flutter/foundation.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'analytics_service.dart';

class ReviewService {
  static final ReviewService _instance = ReviewService._internal();
  factory ReviewService() => _instance;
  ReviewService._internal();

  final InAppReview _inAppReview = InAppReview.instance;
  static const String _reviewFlagKey = 'has_prompted_native_review_v1';
  static const String _successFlagKey = 'has_generated_at_least_one_cv';

  Future<bool> reserveFirstPdfFeedback(String accountId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final key = 'first_pdf_feedback_requested_$accountId';
      if (prefs.getBool(key) ?? false) return false;
      return await prefs.setBool(key, true);
    } catch (_) {
      return false;
    }
  }

  Future<bool> hasGeneratedAtLeastOneCv() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_successFlagKey) ?? false;
  }

  /// Requests the native Google Play / App Store In-App Review sheet directly
  /// once after the user has generated their first CV. Never falls back to a
  /// custom modal or an unsolicited Store Listing redirect.
  Future<void> maybeRequestReview() async {
    final prefs = await SharedPreferences.getInstance();
    final hasPrompted = prefs.getBool(_reviewFlagKey) ?? false;
    final hasGenerated = prefs.getBool(_successFlagKey) ?? false;

    if (hasPrompted) {
      debugPrint(
        '[ReviewService] Native review already prompted before. Skipping.',
      );
      return;
    }

    if (!hasGenerated) {
      debugPrint(
        '[ReviewService] No successful generation detected yet. Skipping.',
      );
      return;
    }

    try {
      final isAvailable = await _inAppReview.isAvailable();
      if (!isAvailable) {
        debugPrint(
          '[ReviewService] Native in-app review is unavailable on this device/build.',
        );
        return;
      }

      await prefs.setBool(_reviewFlagKey, true);
      AnalyticsService().trackGrowth('native_review_requested');
      await _inAppReview.requestReview();
    } catch (e) {
      debugPrint('[ReviewService] Native in-app review error: $e');
    }
  }
}
