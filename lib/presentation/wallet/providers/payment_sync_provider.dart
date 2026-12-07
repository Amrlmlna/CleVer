import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import '../../templates/providers/template_provider.dart';
import 'transaction_provider.dart';

final paymentSyncProvider = Provider<PaymentSyncManager>((ref) {
  final manager = PaymentSyncManager(ref);
  ref.onDispose(manager.dispose);
  return manager;
});

class PaymentSyncManager {
  final Ref _ref;
  bool _disposed = false;
  bool _initialized = false;
  CustomerInfoUpdateListener? _listener;

  PaymentSyncManager(this._ref);

  void init() {
    if (_initialized || _disposed) return;
    _initialized = true;
    _listener = (customerInfo) {
      if (_disposed) return;
      _ref.invalidate(templatesProvider);
      _ref.invalidate(transactionHistoryProvider);
    };
    Purchases.addCustomerInfoUpdateListener(_listener!);
  }

  void dispose() {
    _disposed = true;
    final listener = _listener;
    if (listener != null) {
      Purchases.removeCustomerInfoUpdateListener(listener);
      _listener = null;
    }
  }
}
