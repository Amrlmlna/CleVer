import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../../../core/config/api_config.dart';
import '../../../core/services/analytics_service.dart';
import '../../auth/providers/auth_state_provider.dart';
import '../models/promo_spin_models.dart';

class PromoSpinRepository {
  final http.Client _client;
  final Future<Map<String, String>> Function() _headersProvider;

  PromoSpinRepository({
    http.Client? client,
    Future<Map<String, String>> Function()? headersProvider,
  }) : _client = client ?? http.Client(),
       _headersProvider = headersProvider ?? ApiConfig.getAuthHeaders;

  Future<PromoSpinState> fetchStatus() async {
    final analytics = AnalyticsService();
    void resolved(String status) => analytics.trackEvent(
      'monetization_eligibility_resolved',
      properties: {'spin_state': status, 'monetization_version': 2},
    );
    try {
      final headers = await _headersProvider();
      final response = await _client
          .get(
            Uri.parse('${ApiConfig.baseUrl}/promo/spin-status'),
            headers: headers,
          )
          .timeout(const Duration(seconds: 8));
      if (response.statusCode != 200) {
        resolved('unavailable');
        return const PromoSpinState.ineligible();
      }
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final spin = PromoSpinState.fromJson(body);
      resolved(spin.eligibility.name);
      return spin;
    } catch (e) {
      resolved('unavailable');
      debugPrint('[PromoSpin] fetchStatus failed open: $e');
      return const PromoSpinState.ineligible();
    }
  }

  Future<PromoSpinState> executeSpin() async {
    final headers = await _headersProvider();
    final response = await _client
        .post(Uri.parse('${ApiConfig.baseUrl}/promo/spin'), headers: headers)
        .timeout(const Duration(seconds: 10));

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      return PromoSpinState.fromJson(body);
    }
    if (response.statusCode == 409) {
      return const PromoSpinState.ineligible();
    }
    throw Exception('Spin request failed (${response.statusCode})');
  }
}

final promoSpinRepositoryProvider = Provider<PromoSpinRepository>(
  (ref) => PromoSpinRepository(),
);

class PromoSpinNotifier extends AsyncNotifier<PromoSpinState> {
  @override
  Future<PromoSpinState> build() async {
    String? uid;
    try {
      uid = ref.watch(authStateProvider.select((s) => s.valueOrNull?.uid));
    } catch (_) {
      return const PromoSpinState.ineligible();
    }
    if (uid == null || uid.isEmpty) {
      return const PromoSpinState.ineligible();
    }
    return ref.read(promoSpinRepositoryProvider).fetchStatus();
  }

  Future<void> refresh() async {
    String? uid;
    try {
      uid = ref.read(authStateProvider).valueOrNull?.uid;
    } catch (_) {
      state = const AsyncData(PromoSpinState.ineligible());
      return;
    }
    if (uid == null || uid.isEmpty) {
      state = const AsyncData(PromoSpinState.ineligible());
      return;
    }
    state = AsyncData(
      await ref.read(promoSpinRepositoryProvider).fetchStatus(),
    );
  }

  Future<PromoSpinState> spin() async {
    final nextState = await ref.read(promoSpinRepositoryProvider).executeSpin();
    state = AsyncData(nextState);
    return nextState;
  }

  void markRedeemedLocally() {
    final current = state.valueOrNull;
    if (current == null ||
        current.eligibility == PromoSpinEligibility.ineligible) {
      return;
    }
    state = AsyncData(current.markRedeemed());
  }

  void markExpiredLocally() {
    final current = state.valueOrNull;
    if (current == null || !current.isActive) return;
    state = AsyncData(current.markExpired());
  }
}

final promoSpinProvider =
    AsyncNotifierProvider<PromoSpinNotifier, PromoSpinState>(
      PromoSpinNotifier.new,
    );
