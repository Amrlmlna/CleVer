import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/payment_service.dart';
import '../../auth/providers/auth_state_provider.dart';
import '../../paywall/models/paywall_models.dart';

typedef PaywallPresenter =
    Future<bool> Function(
      BuildContext context, {
      required PaywallSource source,
      String? templateId,
      Map<String, Object>? attribution,
      bool openSpinImmediately,
    });

/// Injectable paywall presenter so export/prompt flow tests can intercept
/// paywall opens without initializing RevenueCat.
final paywallPresenterProvider = Provider<PaywallPresenter>(
  (ref) => PaymentService.presentPaywall,
);

/// Tracks whether an export quota / Pro conversion prompt should be shown
/// when the user returns to Home or their Draft folder after viewing an exported PDF.
final pendingExportPromptProvider = StateProvider<ExportPromptState?>(
  (ref) => null,
);

/// Tracks in-session detection of a device-level free export block (`402 DEVICE_LIMIT_REACHED`),
/// automatically reset whenever auth state changes.
class DeviceLimitReachedNotifier extends Notifier<bool> {
  @override
  bool build() {
    ref.watch(authStateProvider.select((s) => s.valueOrNull?.uid));
    return false;
  }

  void markReached() => state = true;

  void clear() => state = false;
}

final deviceLimitReachedProvider =
    NotifierProvider<DeviceLimitReachedNotifier, bool>(
      DeviceLimitReachedNotifier.new,
    );
