import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:intl/intl.dart';

import '../../../domain/entities/wallet_transaction.dart';
import 'product_name_resolver.dart';

enum TransactionVisualState { active, canceled, expired, legacyExport }

class TransactionPresentation {
  final String title;
  final String subtitle;
  final String? activeUntilLine;
  final String statusBadgeLabel;
  final TransactionVisualState visualState;
  final bool isDayPass;

  const TransactionPresentation({
    required this.title,
    required this.subtitle,
    this.activeUntilLine,
    required this.statusBadgeLabel,
    required this.visualState,
    this.isDayPass = false,
  });
}

class TransactionMonthGroup {
  final String label;
  final List<WalletTransaction> transactions;

  const TransactionMonthGroup({
    required this.label,
    required this.transactions,
  });
}

/// Normalizes raw backend/RevenueCat `WalletTransaction` payloads into clean
/// user-facing Indonesian/English UI copy matching Figma `822:1597`.
abstract final class TransactionPresenter {
  static bool isLifetimeExpiry(DateTime? expiry, DateTime now) {
    if (expiry == null) return false;
    return expiry.difference(now).inDays > 365 * 10;
  }

  static TransactionPresentation present(
    WalletTransaction txn,
    AppLocalizations l10n, {
    DateTime? now,
    String? localeTag,
    bool isLatestSubscriptionEvent = true,
  }) {
    final current = now ?? DateTime.now();
    final rawProduct = '${txn.productDisplayName ?? ''} ${txn.productId ?? ''}'
        .trim();
    final lowerProduct = rawProduct.toLowerCase();
    final isDayPass =
        lowerProduct.contains('24h') ||
        lowerProduct.contains('24 jam') ||
        lowerProduct.contains('daily') ||
        lowerProduct.contains('3d') ||
        lowerProduct.contains('3 hari');

    if (txn.type == 'cv_export') {
      final timeStr = _formatTimestamp(txn.timestamp, localeTag);
      return TransactionPresentation(
        title: l10n.cvExport,
        subtitle: '${l10n.cvExport} · $timeStr',
        statusBadgeLabel: '-${txn.amount} ${l10n.cv}',
        visualState: TransactionVisualState.legacyExport,
      );
    }

    final title = ProductNameResolver.getDisplayName(
      rawProduct.isNotEmpty ? rawProduct : null,
      l10n,
    );
    final eventLabel = _resolveEventLabel(txn, l10n);
    final timeStr = _formatTimestamp(txn.timestamp, localeTag);
    final subtitle = '$eventLabel · $timeStr';

    final visualState = _resolveVisualState(
      txn,
      current,
      isLatestSubscriptionEvent: isLatestSubscriptionEvent,
    );
    final isLifetime =
        visualState == TransactionVisualState.active &&
        isLifetimeExpiry(txn.expiryDate, current);

    String? activeUntilLine;
    if (visualState == TransactionVisualState.active) {
      if (isLifetime) {
        activeUntilLine = l10n.subscriptionActiveLifetime;
      } else if (txn.expiryDate != null) {
        final expiryFormatted = _formatExpiryDate(txn.expiryDate!, localeTag);
        activeUntilLine = l10n.subscriptionActiveUntilDate(expiryFormatted);
      }
    }

    final statusBadgeLabel = switch (visualState) {
      TransactionVisualState.active =>
        isLifetime ? l10n.txStatusLifetime : l10n.txStatusActive,
      TransactionVisualState.canceled => l10n.txStatusCanceled,
      TransactionVisualState.expired => l10n.txStatusExpired,
      TransactionVisualState.legacyExport => '-${txn.amount} ${l10n.cv}',
    };

    return TransactionPresentation(
      title: title,
      subtitle: subtitle,
      activeUntilLine: activeUntilLine,
      statusBadgeLabel: statusBadgeLabel,
      visualState: visualState,
      isDayPass: isDayPass,
    );
  }

  /// Groups newest-first transactions by localized month + year (`desember 2026`).
  static List<TransactionMonthGroup> groupByMonth(
    List<WalletTransaction> transactions, {
    String? localeTag,
  }) {
    final sorted = [...transactions]
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));

    final buckets = <String, List<WalletTransaction>>{};
    for (final txn in sorted) {
      final key = DateFormat('MMMM yyyy', localeTag)
          .format(txn.timestamp.toLocal())
          .toLowerCase();
      buckets.putIfAbsent(key, () => []).add(txn);
    }

    return buckets.entries
        .map(
          (entry) => TransactionMonthGroup(
            label: entry.key,
            transactions: entry.value,
          ),
        )
        .toList();
  }

  static String _formatTimestamp(DateTime dt, String? localeTag) {
    return DateFormat('d MMM, HH:mm', localeTag).format(dt.toLocal()).toLowerCase();
  }

  static String _formatExpiryDate(DateTime dt, String? localeTag) {
    return DateFormat('d MMM y', localeTag).format(dt.toLocal()).toLowerCase();
  }

  static String _resolveEventLabel(
    WalletTransaction txn,
    AppLocalizations l10n,
  ) {
    final normalizedEvent = txn.eventType?.trim().toUpperCase();
    switch (normalizedEvent) {
      case 'INITIAL_PURCHASE':
      case 'NON_RENEWING_PURCHASE':
        return l10n.txEventPurchase;
      case 'RENEWAL':
        return l10n.txEventRenewal;
      case 'CANCELLATION':
        return l10n.txEventCanceled;
      case 'EXPIRATION':
        return l10n.txEventExpired;
      case 'PRODUCT_CHANGE':
        return l10n.txEventPlanChanged;
    }

    switch (txn.status?.toLowerCase()) {
      case 'canceled':
        return l10n.txEventCanceled;
      case 'expired':
        return l10n.txEventExpired;
      default:
        return l10n.txEventActivated;
    }
  }

  static TransactionVisualState _resolveVisualState(
    WalletTransaction txn,
    DateTime now, {
    bool isLatestSubscriptionEvent = true,
  }) {
    final status = txn.status?.toLowerCase();
    final event = txn.eventType?.toUpperCase();

    if (status == 'canceled' || event == 'CANCELLATION') {
      return TransactionVisualState.canceled;
    }
    if (status == 'expired' ||
        event == 'EXPIRATION' ||
        (txn.expiryDate != null && !txn.expiryDate!.isAfter(now))) {
      return TransactionVisualState.expired;
    }
    if (!isLatestSubscriptionEvent) {
      return TransactionVisualState.expired;
    }
    return TransactionVisualState.active;
  }
}
