import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../../../core/config/api_config.dart';
import '../../../data/datasources/remote_cv_datasource.dart';
import '../../../domain/entities/wallet_transaction.dart';
import '../../auth/providers/auth_state_provider.dart';

class TransactionHistoryNotifier
    extends AsyncNotifier<List<WalletTransaction>> {
  final http.Client? _httpClient;

  TransactionHistoryNotifier({http.Client? httpClient})
    : _httpClient = httpClient;

  @override
  Future<List<WalletTransaction>> build() async {
    ref.watch(authStateProvider);
    return _fetchTransactions();
  }

  Future<List<WalletTransaction>> _fetchTransactions() async {
    final headers = await ApiConfig.getAuthHeaders();
    final uri = Uri.parse('${ApiConfig.baseUrl}/wallet/transactions');
    final client = _httpClient;
    final response =
        await (client != null
                ? client.get(uri, headers: headers)
                : http.get(uri, headers: headers))
            .timeout(const Duration(seconds: 20));

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data
          .map(
            (json) => WalletTransaction.fromJson(json as Map<String, dynamic>),
          )
          .toList();
    }

    throw ApiException(response.statusCode, responseBody: response.body);
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _fetchTransactions());
  }
}

final transactionHistoryProvider =
    AsyncNotifierProvider<TransactionHistoryNotifier, List<WalletTransaction>>(
      () => TransactionHistoryNotifier(),
    );
