import 'package:clever/l10n/generated/app_localizations.dart';

class ProductNameResolver {
  /// Normalized tier classifier handling base plans, Play Store `base:offer`
  /// IDs, and Indonesian/English display names uniformly.
  static String? resolveTierSuffix(String? rawName, AppLocalizations l10n) {
    final lower = (rawName ?? '').toLowerCase();
    if (lower.isEmpty) return null;
    if (lower.contains('24h') ||
        lower.contains('24 jam') ||
        lower.contains('daily')) {
      return l10n.subscriptionTier24h;
    }
    if (lower.contains('3d') || lower.contains('3 hari')) {
      return l10n.subscriptionTier3d;
    }
    if (lower.contains('weekly') || lower.contains('minggu')) {
      return l10n.subscriptionTierWeekly;
    }
    if (lower.contains('monthly') || lower.contains('bulan')) {
      return l10n.subscriptionTierMonthly;
    }
    if (lower.contains('yearly') ||
        lower.contains('annual') ||
        lower.contains('tahun')) {
      return l10n.subscriptionTierAnnual;
    }
    if (lower.contains('lifetime') || lower.contains('selamanya')) {
      return l10n.subscriptionTierLifetime;
    }
    return null;
  }

  /// Returns a short display name from a raw product identifier or display name.
  static String getDisplayName(String? rawName, AppLocalizations l10n) {
    final lower = (rawName ?? '').toLowerCase();
    if (lower.contains('24h') ||
        lower.contains('24 jam') ||
        lower.contains('daily')) {
      return l10n.subscriptionPass24hTitle;
    }
    if (lower.contains('3d') || lower.contains('3 hari')) {
      return l10n.subscriptionPass3dTitle;
    }
    if (lower.contains('weekly') || lower.contains('minggu')) {
      return l10n.paywallPlanLabelWeekly;
    }
    if (lower.contains('monthly') || lower.contains('bulan')) {
      return l10n.paywallPlanLabelMonthly;
    }
    if (lower.contains('yearly') ||
        lower.contains('annual') ||
        lower.contains('tahun')) {
      return l10n.paywallPlanLabelAnnual;
    }
    if (lower.contains('lifetime') || lower.contains('selamanya')) {
      return 'Pro · ${l10n.subscriptionTierLifetime}';
    }
    return l10n.jobHunterPass;
  }
}
