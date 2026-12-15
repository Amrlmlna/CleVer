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

  /// Shows a rewarded interstitial ad before a free PDF export.
  ///
  /// Returns `true` if the export should proceed (user earned the reward, or ads
  /// are unavailable/failed to load or show — never punish users for ad failures)
  /// and `false` only when the user dismissed the ad without earning the reward
  /// or the export was abandoned/already showing an ad.
  Future<bool> showForExport(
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

    var rewardRecorded = false;
    String? resolution;
    bool decide(bool allowed) {
      analytics.trackGrowth('ad_decision', {
        ...properties,
        'allowed': allowed,
        'reward_seen': rewardRecorded,
        'reason': resolution ?? 'unknown',
        'elapsed_ms': watch.elapsedMilliseconds,
      });
      return allowed;
    }

    void resolve(String outcome, {int? errorCode}) {
      resolution = outcome;
      analytics.trackGrowth('ad_opportunity_resolved', {
        ...properties,
        'outcome': outcome,
        'elapsed_ms': watch.elapsedMilliseconds,
        if (errorCode != null) 'sdk_error_code': errorCode,
      });
    }

    if (bypass != null) {
      resolve(bypass);
      return decide(true);
    }
    if (!_initialized) {
      resolve('sdk_unavailable');
      return decide(true);
    }

    while (_rewardedInterstitialAd == null &&
        _isLoading &&
        watch.elapsedMilliseconds < 5000 &&
        context.mounted) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    if (!context.mounted) {
      resolve('export_abandoned');
      return decide(false);
    }
    if (_isShowing) {
      resolve('already_showing');
      return decide(false);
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
      return decide(true);
    }

    _rewardedInterstitialAd = null;
    _isShowing = true;
    final finished = Completer<bool>();
    var dismissed = false;
    Timer? graceTimer;

    void completeResult(bool allowed) {
      graceTimer?.cancel();
      graceTimer = null;
      if (!finished.isCompleted) {
        finished.complete(decide(allowed));
      }
    }

    void finish(String outcome, {int? errorCode}) {
      if (dismissed || finished.isCompleted) return;
      dismissed = true;
      resolve(outcome, errorCode: errorCode);
      _isShowing = false;
      _loadRewardedInterstitialAd();

      if (outcome == 'show_failed' || rewardRecorded) {
        unawaited(ad.dispose());
        completeResult(true);
        return;
      }

      // Some mediation adapters report the reward just after dismissal.
      graceTimer = Timer(const Duration(milliseconds: 500), () {
        unawaited(ad.dispose());
        completeResult(rewardRecorded);
      });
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
          if (dismissed) {
            unawaited(ad.dispose());
            completeResult(true);
          }
        },
      );
    } catch (_) {
      finish('show_failed');
    }
    return finished.future;
  }

  void dispose() {
    _rewardedInterstitialAd?.dispose();
  }
}

final adService = AdService();

final adServiceProvider = Provider<AdService>((ref) {
  return adService;
});
