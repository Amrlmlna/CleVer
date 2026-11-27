import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:clever/l10n/generated/app_localizations.dart';
import '../../templates/providers/template_provider.dart';
import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_dimensions.dart';
import '../../../core/theme/clever/clever_typography.dart';

class DeleteAccountVerificationContent extends ConsumerWidget {
  final bool keepLocalData;
  final ValueChanged<bool> onRetentionChanged;

  const DeleteAccountVerificationContent({
    super.key,
    required this.keepLocalData,
    required this.onRetentionChanged,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final templatesAsync = ref.watch(templatesProvider);

    final template = templatesAsync.maybeWhen(
      data: (templates) => templates.isNotEmpty ? templates.first : null,
      orElse: () => null,
    );
    final isSubscribed = template?.isSubscribed ?? false;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
          decoration: BoxDecoration(
            color: CleverColors.surfaceSelected,
            borderRadius: BorderRadius.circular(CleverRadius.card),
          ),
          child: Column(
            children: [
              Text(
                l10n.membershipStatus,
                style: CleverTypography.microWeight(FontWeight.w600).copyWith(
                  color: CleverColors.textSecondary,
                ),
              ),
              const SizedBox(height: CleverSpacing.space8),
              Text(
                isSubscribed ? l10n.activePass : l10n.free,
                style: CleverTypography.h2.copyWith(
                  color: isSubscribed
                      ? CleverColors.textSuccess
                      : CleverColors.textPrimary,
                ),
              ),
              if (isSubscribed) ...[
                const SizedBox(height: CleverSpacing.space4),
                Text(
                  l10n.jobHunterPass,
                  style: CleverTypography.caption.copyWith(
                    color: CleverColors.textSecondary,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: CleverSpacing.space16),
        if (isSubscribed) ...[
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: CleverColors.surfaceSelected,
              borderRadius: BorderRadius.circular(CleverRadius.card),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.warning_amber_rounded,
                  color: CleverColors.textDanger,
                  size: 20,
                ),
                const SizedBox(width: CleverSpacing.space16),
                Expanded(
                  child: Text(
                    l10n.subscriptionWarning,
                    style: CleverTypography.bodySm.copyWith(
                      color: CleverColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: CleverSpacing.space16),
        ],
        Container(
          decoration: BoxDecoration(
            color: CleverColors.surfaceSelected,
            borderRadius: BorderRadius.circular(CleverRadius.card),
          ),
          child: SwitchListTile(
            value: keepLocalData,
            onChanged: onRetentionChanged,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 4,
            ),
            title: Text(
              l10n.keepLocalData,
              style: CleverTypography.bodyStrong.copyWith(
                color: CleverColors.textPrimary,
              ),
            ),
            subtitle: Text(
              l10n.clearLocalData,
              style: CleverTypography.caption.copyWith(
                color: CleverColors.textSecondary,
              ),
            ),
            activeThumbColor: CleverColors.bgCanvas,
            activeTrackColor: CleverColors.surfaceInverse,
          ),
        ),
      ],
    );
  }
}
