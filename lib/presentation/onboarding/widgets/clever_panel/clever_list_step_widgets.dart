import 'package:flutter/material.dart';
import 'package:flutter_micro_interactions/flutter_micro_interactions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/clever/clever_colors.dart';
import '../../../../core/theme/clever/clever_dimensions.dart';
import '../../../../core/theme/clever/clever_typography.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../common/widgets/clever/clever_confirm_sheet.dart';
import '../../../common/widgets/clever/clever_entry_list.dart';
import '../../../common/widgets/clever/clever_nav_action_bar.dart';
import '../../providers/onboarding_provider.dart';

/// Shared chrome for onboarding list steps (experience, education,
/// certification, skills): title, subtitle, list header, empty-or-content
/// area, and bottom navigation bar with dynamic skip/next label.
class CleverPanelListStep extends ConsumerWidget {
  const CleverPanelListStep({
    super.key,
    required this.title,
    required this.subtitle,
    required this.isEmpty,
    required this.emptyPrompt,
    required this.onAdd,
    required this.onNext,
    required this.child,
  });

  static const _emptyIllustration = 'assets/images/EmptyStateImage.png';

  final String title;
  final String subtitle;
  final bool isEmpty;
  final String emptyPrompt;
  final VoidCallback onAdd;
  final VoidCallback onNext;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 8, 33, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: CleverTypography.h1.copyWith(
              color: CleverColors.textOnInverse,
            ),
          ),
          const SizedBox(height: CleverSpacing.space8),
          Text(
            subtitle,
            style: CleverTypography.body.copyWith(
              color: CleverColors.textOnInverse,
            ),
          ),
          const SizedBox(height: CleverSpacing.space24),
          CleverListHeader(onAdd: onAdd),
          const SizedBox(height: CleverSpacing.space32),
          Expanded(
            child: isEmpty
                ? CleverListEmptyState(
                    illustration: _emptyIllustration,
                    prompt: emptyPrompt,
                    onTap: onAdd,
                  )
                : child,
          ),
          const SizedBox(height: CleverSpacing.space16),
          CleverNavActionBar(
            tone: CleverNavTone.cream,
            onBack: () => ref.read(onboardingFormProvider.notifier).prevPage(),
            nextLabel: isEmpty ? l10n.cleverSkip : l10n.next,
            onNext: onNext,
          ),
        ],
      ),
    );
  }
}

/// Shared delete confirmation for panel list entries.
Future<bool> confirmPanelItemDelete(
  BuildContext context, {
  required String title,
  required String message,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final confirmed = await CleverConfirmSheet.show(
    context,
    title: title,
    message: message,
    confirmLabel: l10n.cleverConfirmDelete,
  );
  return confirmed == true && context.mounted;
}

/// Staging empty state: illustration + title + tappable prompt.
class CleverListEmptyState extends StatelessWidget {
  const CleverListEmptyState({
    super.key,
    required this.illustration,
    required this.prompt,
    required this.onTap,
  });

  final String illustration;
  final String prompt;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Flexible so a taller illustration (or a short viewport) scales the
          // picture down instead of overflowing the step.
          Flexible(
            child: Image.asset(
              illustration,
              width: 207,
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(height: CleverSpacing.space24),
          Text(
            l10n.cleverEmptyTitle,
            style: CleverTypography.h2.copyWith(
              color: CleverColors.textOnInverse,
            ),
          ),
          const SizedBox(height: CleverSpacing.space8),
          GestureDetector(
            onTap: onTap,
            child: Text(
              prompt,
              style: CleverTypography.bodySm.copyWith(
                color: CleverColors.textOnInverse.withValues(alpha: 0.62),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Scrollable entry list with a fade into the midnight sheet at the bottom.
/// Entries are separated by a hairline rule that rides along with its row
/// so the rule never appears before the row it belongs to.
class CleverPanelEntryList extends StatelessWidget {
  const CleverPanelEntryList({
    super.key,
    required this.itemCount,
    required this.rowBuilder,
  });

  final int itemCount;
  final Widget Function(int index) rowBuilder;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: SingleChildScrollView(
            // StaggeredItem (not StaggeredList — that one is itself a
            // ListView and cannot nest inside this scrollable).
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < itemCount; i++)
                  StaggeredItem(
                    index: i,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        rowBuilder(i),
                        if (i != itemCount - 1) const CleverEntryDivider(),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: 48,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    CleverColors.surfaceInverse.withValues(alpha: 0),
                    CleverColors.surfaceInverse,
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
