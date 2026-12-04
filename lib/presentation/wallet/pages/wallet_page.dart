import 'package:flutter/material.dart';
import 'package:flutter_micro_interactions/flutter_micro_interactions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:intl/intl.dart';
import '../../templates/providers/template_provider.dart';
import '../../profile/providers/profile_provider.dart';
import '../widgets/subscription_status_card.dart';
import '../widgets/wallet_empty_state.dart';
import '../utils/product_name_resolver.dart';
import '../providers/transaction_provider.dart';
import '../../../core/services/payment_service.dart';
import '../../paywall/models/paywall_models.dart';
import '../../../core/utils/subscription_formatter.dart';
import '../../auth/utils/auth_guard.dart';
import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_dimensions.dart';
import '../../../core/theme/clever/clever_typography.dart';
import '../../common/widgets/clever_page_header.dart';
import '../../common/widgets/notification_bell_button.dart';
import '../../common/widgets/profile_avatar.dart';
import 'package:go_router/go_router.dart';

class WalletPage extends ConsumerWidget {
  const WalletPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final templatesAsync = ref.watch(templatesProvider);
    final profile = ref.watch(masterProfileProvider);
    final transactionAsync = ref.watch(transactionHistoryProvider);
    final cardHolder = profile?.fullName.toUpperCase() ?? "CLEVER MEMBER";
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: CleverColors.bgCanvas,
      body: Column(
        children: [
          // --- HEADER BAND (shared Clever design) ---
          CleverPageHeader(
            title: l10n.wallet,
            trailing: const Row(
              children: [
                NotificationBellButton(),
                SizedBox(width: 8),
                ProfileAvatar(),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                templatesAsync.when(
                  data: (templates) {
                    final isSubscribed = templates.any((t) => t.isSubscribed);
                    final expiryDate = templates.isNotEmpty
                        ? templates.first.subscriptionExpiry
                        : null;
                    final isLifetime =
                        isSubscribed &&
                        expiryDate != null &&
                        expiryDate.difference(DateTime.now()).inDays > 365 * 10;

                    return SubscriptionStatusCard(
                      isSubscribed: isSubscribed,
                      expiryDate: expiryDate,
                      cardHolder: cardHolder,
                      onAction: isLifetime
                          ? () {}
                          : AuthGuard.protected(
                              context,
                              () async {
                                final purchased =
                                    await PaymentService.presentPaywall(
                                      context,
                                      source: PaywallSource.wallet,
                                    );
                                if (purchased) {
                                  ref.invalidate(templatesProvider);
                                  ref.invalidate(transactionHistoryProvider);
                                }
                              },
                              featureTitle: l10n.authWallBuyCredits,
                              featureDescription: l10n.authWallBuyCreditsDesc,
                            ),
                    );
                  },
                  loading: () => SubscriptionStatusCard(
                    isSubscribed: false,
                    cardHolder: cardHolder,
                    onAction: () {},
                    isLoading: true,
                  ),
                  error: (error, stack) => SubscriptionStatusCard(
                    isSubscribed: false,
                    cardHolder: cardHolder,
                    onAction: () {},
                  ),
                ),
              ],
            ),
          ),

          // --- RECENT TRANSACTIONS SECTION (home "pdf terbaru" pattern) ---
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 40, 24, 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.recentTransactions,
                  style: CleverTypography.h4.copyWith(
                    color: CleverColors.textPrimary,
                  ),
                ),
                TapFeedback.scale(
                  child: GestureDetector(
                    onTap: () => context.push('/wallet/history'),
                    child: Text(
                      l10n.viewAll,
                      style: CleverTypography.bodyStrong.copyWith(
                        color: CleverColors.textPrimary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(transactionHistoryProvider);
                ref.invalidate(templatesProvider);
              },
              child: transactionAsync.when(
                data: (transactions) {
                  if (transactions.isEmpty) {
                    return ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      children: const [WalletEmptyState()],
                    );
                  }

                  final latestTransactions = transactions.take(3).toList();

                  return ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    itemCount: latestTransactions.length,
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: CleverSpacing.space16),
                    itemBuilder: (context, index) {
                      final txn = latestTransactions[index];
                      final isAdd = txn.isAddition;
                      final isSubUpdate = txn.type == 'subscription_update';

                      return TapFeedback.scale(
                        child: GestureDetector(
                          onTap: () => context.push('/wallet/history'),
                          child: Container(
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
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        isSubUpdate
                                            ? ProductNameResolver
                                                  .getDisplayName(
                                                txn.productDisplayName,
                                                l10n,
                                              )
                                            : (isAdd
                                                  ? l10n.unlockFeatures
                                                  : l10n.cvExport),
                                        style: CleverTypography.bodyStrong
                                            .copyWith(
                                          color: CleverColors.textPrimary,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(
                                        height: CleverSpacing.space4,
                                      ),
                                      Text(
                                        DateFormat(
                                          'MMM d, h:mm a',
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
                                    const SizedBox(
                                      height: CleverSpacing.space4,
                                    ),
                                    Container(
                                      width: 32,
                                      height: 32,
                                      decoration: const BoxDecoration(
                                        color: CleverColors.surfaceInverse,
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.arrow_outward_rounded,
                                        color: CleverColors.textOnDark,
                                        size: 16,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
                loading: () => const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32.0),
                    child: CircularProgressIndicator(),
                  ),
                ),
                error: (err, _) => Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Text(
                      l10n.failedToLoadTransactions,
                      style: CleverTypography.label.copyWith(
                        color: CleverColors.textDanger,
                      ),
                    ),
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
