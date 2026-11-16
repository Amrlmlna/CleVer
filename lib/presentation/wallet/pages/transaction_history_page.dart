import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:intl/intl.dart';
import 'package:clever/core/theme/clever/clever_colors.dart';
import 'package:clever/core/theme/clever/clever_dimensions.dart';
import 'package:clever/core/theme/clever/clever_typography.dart';
import 'package:clever/core/utils/subscription_formatter.dart';
import '../providers/transaction_provider.dart';
import '../utils/product_name_resolver.dart';
import '../widgets/wallet_empty_state.dart';
import '../../common/widgets/clever_page_header.dart';
import '../../templates/providers/template_provider.dart';

class TransactionHistoryPage extends ConsumerStatefulWidget {
  const TransactionHistoryPage({super.key});

  @override
  ConsumerState<TransactionHistoryPage> createState() =>
      _TransactionHistoryPageState();
}

class _TransactionHistoryPageState
    extends ConsumerState<TransactionHistoryPage> {
  @override
  Widget build(BuildContext context) {
    final transactionAsync = ref.watch(transactionHistoryProvider);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: CleverColors.bgCanvas,
      body: Column(
        children: [
          // --- HEADER BAND (shared Clever design) ---
          CleverPageHeader(title: l10n.transactionHistory),

          Expanded(
            child: transactionAsync.when(
              data: (transactions) {
                // Prioritize subscription related transactions
                final sortedTxns = [...transactions];
                sortedTxns.sort((a, b) => b.timestamp.compareTo(a.timestamp));

                if (sortedTxns.isEmpty) {
                  return ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    children: const [WalletEmptyState()],
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async {
                    ref.invalidate(transactionHistoryProvider);
                    ref.invalidate(templatesProvider);
                  },
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 24,
                    ),
                    itemCount: sortedTxns.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: CleverSpacing.space16),
                    itemBuilder: (context, index) {
                      final txn = sortedTxns[index];
                      final isAdd = txn.isAddition;
                      final isSubUpdate = txn.type == 'subscription_update';

                      return Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: CleverColors.surfaceSelected,
                          borderRadius: BorderRadius.circular(
                            CleverRadius.button,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: CleverColors.surfaceInverse,
                                borderRadius: BorderRadius.circular(
                                  CleverRadius.field,
                                ),
                              ),
                              child: Icon(
                                isSubUpdate
                                    ? Icons.verified_user_rounded
                                    : (isAdd
                                          ? Icons.add_rounded
                                          : Icons.file_upload_outlined),
                                color: CleverColors.textOnDark,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: CleverSpacing.space16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    isSubUpdate
                                        ? ProductNameResolver.getDisplayName(
                                            txn.productDisplayName,
                                            l10n,
                                          )
                                        : (isAdd
                                              ? l10n.unlockFeatures
                                              : l10n.cvExport),
                                    style: CleverTypography.bodyStrong.copyWith(
                                      color: CleverColors.textPrimary,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: CleverSpacing.space4),
                                  Text(
                                    DateFormat(
                                      'dd MMM yyyy, HH:mm',
                                    ).format(txn.timestamp),
                                    style: CleverTypography.micro.copyWith(
                                      color: CleverColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: CleverSpacing.space12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  isSubUpdate
                                      ? SubscriptionFormatter
                                            .formatTransactionStatus(
                                            txn,
                                            l10n,
                                          )
                                      : '${isAdd ? '+' : '-'}${txn.amount} ${l10n.cv}',
                                  style: CleverTypography.microWeight(
                                    FontWeight.w600,
                                  ).copyWith(
                                    color: isAdd && !isSubUpdate
                                        ? CleverColors.textSuccess
                                        : CleverColors.textPrimary,
                                  ),
                                ),
                                if (isSubUpdate) ...[
                                  const SizedBox(height: CleverSpacing.space4),
                                  Text(
                                    l10n.added,
                                    style: CleverTypography.micro.copyWith(
                                      color: CleverColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(
                child: Text(
                  l10n.failedToLoadTransactions,
                  style: CleverTypography.label.copyWith(
                    color: CleverColors.textDanger,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
