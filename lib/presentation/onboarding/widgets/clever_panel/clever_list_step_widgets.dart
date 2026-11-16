import 'package:flutter/material.dart';
import 'package:flutter_micro_interactions/flutter_micro_interactions.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/theme/clever/clever_colors.dart';
import '../../../../core/theme/clever/clever_dimensions.dart';
import '../../../../core/theme/clever/clever_typography.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../common/widgets/clever/clever_entry_list.dart';

export '../../../common/widgets/clever/clever_entry_list.dart'
    show
        CleverAddCircleButton,
        CleverEntryColumn,
        CleverEntryDivider,
        CleverEntryRow,
        CleverEntrySurface,
        CleverListHeader;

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
          Flexible(child: SvgPicture.asset(illustration, width: 229)),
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
class CleverEntryList extends StatelessWidget {
  const CleverEntryList({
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
