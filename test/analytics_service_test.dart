import 'package:clever/core/services/analytics_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AnalyticsService analytics;
  late List<(String, Map<String, Object>)> events;
  final context = <String, Object>{
    'analytics_schema': 2,
    'analytics_environment': 'development',
    'app_platform': kIsWeb ? 'web' : defaultTargetPlatform.name,
  };

  setUp(() {
    events = [];
    analytics = AnalyticsService.forTesting((name, properties) async {
      events.add((name, properties));
    });
  });

  test('property-free helpers receive the shared context', () async {
    await analytics.trackCvTailorStarted();
    expect(events.single.$1, 'cv_tailor_started');
    expect(events.single.$2, context);
  });

  test('paywall fields and optional omissions survive enrichment', () async {
    await analytics.trackPaywallOpened(source: 'wallet', defaultTier: 'annual');
    expect(events.single.$1, 'paywall_opened');
    expect(events.single.$2, {
      ...context,
      'source': 'wallet',
      'default_tier': 'annual',
    });
  });

  test('growth events retain the prefix and emit exactly once', () {
    analytics.trackGrowth('pdf_saved', {'attempt_id': 'a1', 'path': 'free'});
    expect(events.single.$1, 'growth_pdf_saved');
    expect(events.single.$2, {...context, 'attempt_id': 'a1', 'path': 'free'});
  });

  test('runtime context wins without modifying the caller map', () async {
    const input = {
      'analytics_environment': 'production',
      'analytics_schema': 99,
      'app_platform': 'invalid',
      'from_downsell': false,
    };
    await analytics.trackEvent('purchase_cancelled', properties: input);
    expect(events.single.$2, {...context, 'from_downsell': false});
  });

  test('capture failure does not interrupt the product flow', () async {
    final failing = AnalyticsService.forTesting((_, _) async {
      throw StateError('offline');
    });
    await failing.trackCvTailorStarted();
  });
}
