import 'package:flutter/material.dart';
import 'package:flutter_micro_interactions/flutter_micro_interactions.dart';

import '../../../../core/theme/clever/clever_colors.dart';
import '../../../../core/theme/clever/clever_dimensions.dart';
import '../../../../core/theme/clever/clever_typography.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// The surface an entry list sits on.
///
/// - [midnight] the onboarding input panel (dark sheet, cream ink).
/// - [canvas] the cream career-bank page (light sheet, midnight ink).
enum CleverEntrySurface { midnight, canvas }

/// Ink of one entry list on one surface.
class _EntryInk {
  const _EntryInk({
    required this.title,
    required this.meta,
    required this.affordance,
    required this.divider,
    required this.stroke,
  });

  final Color title;
  final Color meta;
  final Color affordance;
  final Color divider;
  final Color stroke;

  factory _EntryInk.of(CleverEntrySurface surface) => switch (surface) {
    CleverEntrySurface.midnight => _EntryInk(
      title: CleverColors.textOnInverse,
      meta: CleverColors.textOnInverse.withValues(alpha: 0.62),
      affordance: CleverColors.textOnInverse,
      divider: CleverColors.textOnInverse.withValues(alpha: 0.14),
      stroke: CleverColors.textOnInverse,
    ),
    CleverEntrySurface.canvas => _EntryInk(
      title: CleverColors.textPrimary,
      meta: CleverColors.textSecondary,
      affordance: CleverColors.textPrimary,
      divider: CleverColors.borderSubtle,
      stroke: CleverColors.textPrimary,
    ),
  };
}

/// "daftar" label + the round add button shared by every list step. The "+"
/// sits inside a thin circle so it reads as a button rather than a glyph
/// floating next to the label.
class CleverListHeader extends StatelessWidget {
  const CleverListHeader({
    super.key,
    required this.onAdd,
    this.surface = CleverEntrySurface.midnight,
  });

  final VoidCallback onAdd;
  final CleverEntrySurface surface;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final ink = _EntryInk.of(surface);

    return Row(
      children: [
        Text(
          l10n.cleverListLabel,
          style: CleverTypography.h3.copyWith(color: ink.title),
        ),
        const Spacer(),
        CleverAddCircleButton(onTap: onAdd, surface: surface),
      ],
    );
  }
}

/// Circular outline button carrying the "+" glyph — the add affordance.
class CleverAddCircleButton extends StatelessWidget {
  const CleverAddCircleButton({
    super.key,
    required this.onTap,
    this.surface = CleverEntrySurface.midnight,
  });

  final VoidCallback onTap;
  final CleverEntrySurface surface;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final ink = _EntryInk.of(surface);

    return Semantics(
      button: true,
      label: l10n.add,
      child: Material(
        color: Colors.transparent,
        shape: CircleBorder(
          side: BorderSide(color: ink.stroke, width: CleverStrokes.hairline),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 40,
            height: 40,
            child: Icon(Icons.add, size: 20, color: ink.affordance),
          ),
        ),
      ),
    );
  }
}

/// One entry of the list: title over a muted meta line, with the ↗
/// affordance on the right. The row has no surface of its own — the sheet
/// is the background and a hairline rule separates the entries, so the list
/// reads as one block instead of a stack of pills.
///
/// Tap edits the entry, long-press deletes it.
class CleverEntryRow extends StatelessWidget {
  const CleverEntryRow({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.onLongPress,
    this.details,
    this.surface = CleverEntrySurface.midnight,
  });

  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  /// Optional extra content under the meta line (a description, subject
  /// chips, ...).
  final Widget? details;

  final CleverEntrySurface surface;

  @override
  Widget build(BuildContext context) {
    final ink = _EntryInk.of(surface);

    // TapFeedback without onTap: the tap-down listener drives the press
    // animation while the inner InkWell keeps ownership of tap/long-press.
    return Material(
      color: Colors.transparent,
      child: TapFeedback.scale(
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              vertical: CleverSpacing.space16,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: CleverTypography.bodyStrong.copyWith(
                          color: ink.title,
                        ),
                      ),
                      const SizedBox(height: CleverSpacing.space4),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: CleverTypography.caption.copyWith(
                          color: ink.meta,
                        ),
                      ),
                      if (details != null) ...[
                        const SizedBox(height: CleverSpacing.space8),
                        details!,
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: CleverSpacing.space12),
                Icon(Icons.north_east, size: 18, color: ink.affordance),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Hairline rule between two entries.
class CleverEntryDivider extends StatelessWidget {
  const CleverEntryDivider({
    super.key,
    this.surface = CleverEntrySurface.midnight,
  });

  final CleverEntrySurface surface;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: CleverStrokes.hairline,
      margin: const EdgeInsets.symmetric(vertical: CleverSpacing.space4),
      color: _EntryInk.of(surface).divider,
    );
  }
}

/// Rows + rules, without its own scroll view — for pages that scroll as a
/// whole (the career-bank sections).
class CleverEntryColumn extends StatelessWidget {
  const CleverEntryColumn({
    super.key,
    required this.itemCount,
    required this.rowBuilder,
    this.surface = CleverEntrySurface.midnight,
  });

  final int itemCount;
  final Widget Function(int index) rowBuilder;
  final CleverEntrySurface surface;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < itemCount; i++) ...[
          rowBuilder(i),
          if (i != itemCount - 1) CleverEntryDivider(surface: surface),
        ],
      ],
    );
  }
}
