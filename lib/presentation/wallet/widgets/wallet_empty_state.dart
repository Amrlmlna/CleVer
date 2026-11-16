import 'package:flutter/material.dart';
import 'package:clever/l10n/generated/app_localizations.dart';

import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_typography.dart';

/// Wallet/transaction-history empty state: receipt + card illustration,
/// title, subtitle — same shape as the home and notifications empty states.
class WalletEmptyState extends StatelessWidget {
  const WalletEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      children: [
        Image.asset(
          'assets/images/empty_transactions.png',
          width: 190,
          fit: BoxFit.contain,
        ),
        const SizedBox(height: 16),
        Text(
          l10n.noTransactionsYet,
          style: CleverTypography.h4.copyWith(
            color: CleverColors.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.walletEmptySubtitle,
          style: CleverTypography.label.copyWith(
            color: CleverColors.textPrimary,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
