import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart' show kDebugMode, kIsWeb;
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'analytics_service.dart';

class AdService {
  RewardedInterstitialAd? _rewardedInterstitialAd;
  bool _isLoading = false;
  bool _isShowing = false;
  bool _initialized = false;
  int? _loadErrorCode;

  bool get _isEnabled =>
      dotenv.isInitialized && dotenv.env['ENABLE_ADS'] == 'true';

  String get _adUnitId {
    if (kIsWeb) return '';
    if (Platform.isAndroid) {
      return dotenv.env['ADMOB_INTERSTITIAL_ANDROID'] ?? '';
    } else if (Platform.isIOS) {
      return dotenv.env['ADMOB_INTERSTITIAL_IOS'] ?? '';
    }
    return '';
  }

  Future<void> init() async {
    if (!_isEnabled) {
      debugPrint('[AdService] Ads are disabled via .env');
      return;
    }
    try {
      if (kDebugMode) {
        // Register test device in debug builds only
        await MobileAds.instance.updateRequestConfiguration(
          RequestConfiguration(
            testDeviceIds: ['C02FA2EAD35709DDBBC81E7F501323C1'],
          ),
        );
      }

      await MobileAds.instance.initialize();
      _initialized = true;
      debugPrint('[AdService] SDK Initialized successfully');
      _loadRewardedInterstitialAd();
    } catch (e) {
      debugPrint('[AdService] Error initializing MobileAds: $e');
    }
  }

  void _loadRewardedInterstitialAd() {
    if (!_initialized || _adUnitId.isEmpty || _isLoading) return;

    _isLoading = true;
    _loadErrorCode = null;
    debugPrint(
      '[AdService] Attempting to load Rewarded Interstitial Ad: $_adUnitId',
    );

    RewardedInterstitialAd.load(
      adUnitId: _adUnitId,
      request: const AdRequest(),
      rewardedInterstitialAdLoadCallback: RewardedInterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          debugPrint('[AdService] Rewarded Interstitial Ad LOADED');
          _rewardedInterstitialAd = ad;
          _isLoading = false;
        },
        onAdFailedToLoad: (LoadAdError error) {
          debugPrint(
            '[AdService] Rewarded Interstitial FAILED to load: ${error.code} - ${error.message}',
          );
          _loadErrorCode = error.code;
          _isLoading = false;
        },
      ),
    );
  }

  Future<void> showForExport(
    BuildContext context, {
    required String attemptId,
  }) async {
    final analytics = AnalyticsService();
    final watch = Stopwatch()..start();
    final properties = {
      'attempt_id': attemptId,
      'placement': 'free_pdf_export',
    };
    final bypass = switch (true) {
      _ when !_isEnabled => 'ads_disabled',
      _ when kIsWeb || !(Platform.isAndroid || Platform.isIOS) =>
        'unsupported_platform',
      _ when _adUnitId.isEmpty => 'missing_ad_unit',
      _ => null,
    };
    analytics.trackGrowth('ad_opportunity_started', {
      ...properties,
      'eligible': bypass == null,
    });

    void resolve(String outcome, {int? errorCode}) {
      analytics.trackGrowth('ad_opportunity_resolved', {
        ...properties,
        'outcome': outcome,
        'elapsed_ms': watch.elapsedMilliseconds,
        if (errorCode != null) 'sdk_error_code': errorCode,
      });
    }

    if (bypass != null) {
      resolve(bypass);
      return;
    }
    if (!_initialized) {
      resolve('sdk_unavailable');
      return;
    }

    while (_rewardedInterstitialAd == null &&
        _isLoading &&
        watch.elapsedMilliseconds < 5000 &&
        context.mounted) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    if (!context.mounted) {
      resolve('export_abandoned');
      return;
    }
    if (_isShowing) {
      resolve('already_showing');
      return;
    }
    final ad = _rewardedInterstitialAd;
    if (ad == null) {
      final code = _loadErrorCode;
      resolve(
        _isLoading
            ? 'load_timeout'
            : code == null
            ? 'not_ready'
            : 'load_failed',
        errorCode: code,
      );
      _loadRewardedInterstitialAd();
      return;
    }

    _rewardedInterstitialAd = null;
    _isShowing = true;
    final finished = Completer<void>();
    var rewardRecorded = false;
    void finish(String outcome, {int? errorCode}) {
      if (finished.isCompleted) return;
      resolve(outcome, errorCode: errorCode);
      finished.complete();
      _isShowing = false;
      if (outcome == 'dismissed' && !rewardRecorded) {
        // Some mediation adapters report the reward just after dismissal.
        Timer(const Duration(seconds: 2), () => unawaited(ad.dispose()));
      } else {
        unawaited(ad.dispose());
      }
      _loadRewardedInterstitialAd();
    }

    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (_) =>
          analytics.trackGrowth('ad_shown', properties),
      onAdImpression: (_) => analytics.trackGrowth('ad_impression', properties),
      onAdDismissedFullScreenContent: (_) => finish('dismissed'),
      onAdFailedToShowFullScreenContent: (_, error) =>
          finish('show_failed', errorCode: error.code),
    );
    try {
      await ad.show(
        onUserEarnedReward: (_, reward) {
          if (rewardRecorded) return;
          rewardRecorded = true;
          analytics.trackGrowth('ad_reward_earned', {
            ...properties,
            'reward_amount': reward.amount,
          });
        },
      );
    } catch (_) {
      finish('show_failed');
    }
    await finished.future;
  }

  void dispose() {
    _rewardedInterstitialAd?.dispose();
  }
}

final adService = AdService();

final adServiceProvider = Provider<AdService>((ref) {
  return adService;
});
