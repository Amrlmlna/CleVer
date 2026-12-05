import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_micro_interactions/flutter_micro_interactions.dart';

import '../../../../core/theme/clever/clever_colors.dart';
import '../../../../core/theme/clever/clever_typography.dart';

/// Compact page switcher in Clever's pill/circle language with a localized
/// item-range caption underneath. Hidden automatically when [totalPages] <= 1.
class CleverPaginationBar extends StatelessWidget {
  const CleverPaginationBar({
    super.key,
    required this.currentPage,
    required this.totalPages,
    required this.rangeLabel,
    required this.onPageChanged,
  });

  /// Zero-based index of the active page.
  final int currentPage;
  final int totalPages;
  final String rangeLabel;
  final ValueChanged<int> onPageChanged;

  /// Computes up to 5 page slots (with `null` representing an ellipsis).
  static List<int?> buildPageSlots(int currentPage, int totalPages) {
    if (totalPages <= 0) return const [];
    if (totalPages <= 5) {
      return [for (var i = 0; i < totalPages; i++) i];
    }
    final clamped = currentPage.clamp(0, totalPages - 1);
    if (clamped <= 1) {
      return [0, 1, 2, null, totalPages - 1];
    }
    if (clamped >= totalPages - 2) {
      return [0, null, totalPages - 3, totalPages - 2, totalPages - 1];
    }
    return [0, null, clamped, null, totalPages - 1];
  }

  @override
  Widget build(BuildContext context) {
    if (totalPages <= 1) return const SizedBox.shrink();

    final l10n = AppLocalizations.of(context)!;
    final clamped = currentPage.clamp(0, totalPages - 1);
    final slots = buildPageSlots(clamped, totalPages);
    final canGoPrev = clamped > 0;
    final canGoNext = clamped < totalPages - 1;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _NavArrowButton(
                buttonKey: const ValueKey('pagination_prev'),
                icon: Icons.chevron_left_rounded,
                semanticLabel: l10n.paginationPrevious,
                enabled: canGoPrev,
                onTap: () => onPageChanged(clamped - 1),
              ),
              const SizedBox(width: 6),
              for (var i = 0; i < slots.length; i++) ...[
                if (i > 0) const SizedBox(width: 6),
                if (slots[i] == null)
                  SizedBox(
                    width: 22,
                    child: Center(
                      child: Text(
                        '…',
                        style: CleverTypography.label.copyWith(
                          color: CleverColors.textSecondary,
                        ),
                      ),
                    ),
                  )
                else
                  _PageCircleButton(
                    page: slots[i]!,
                    active: slots[i] == clamped,
                    onTap: () => onPageChanged(slots[i]!),
                  ),
              ],
              const SizedBox(width: 6),
              _NavArrowButton(
                buttonKey: const ValueKey('pagination_next'),
                icon: Icons.chevron_right_rounded,
                semanticLabel: l10n.paginationNext,
                enabled: canGoNext,
                onTap: () => onPageChanged(clamped + 1),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          rangeLabel,
          style: CleverTypography.micro.copyWith(
            color: CleverColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _NavArrowButton extends StatelessWidget {
  const _NavArrowButton({
    required this.buttonKey,
    required this.icon,
    required this.semanticLabel,
    required this.enabled,
    required this.onTap,
  });

  final Key buttonKey;
  final IconData icon;
  final String semanticLabel;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final circle = Opacity(
      opacity: enabled ? 1.0 : 0.35,
      child: Container(
        width: 36,
        height: 36,
        decoration: const BoxDecoration(
          color: CleverColors.surfaceSelected,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 20, color: CleverColors.textPrimary),
      ),
    );

    return Semantics(
      button: true,
      enabled: enabled,
      label: semanticLabel,
      child: enabled
          ? TapFeedback.scale(
              child: GestureDetector(
                key: buttonKey,
                onTap: onTap,
                behavior: HitTestBehavior.opaque,
                child: circle,
              ),
            )
          : KeyedSubtree(key: buttonKey, child: circle),
    );
  }
}

class _PageCircleButton extends StatelessWidget {
  const _PageCircleButton({
    required this.page,
    required this.active,
    required this.onTap,
  });

  final int page;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final circle = Container(
      width: 36,
      height: 36,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: active
            ? CleverColors.surfaceInverse
            : CleverColors.surfaceSelected.withValues(alpha: 0.65),
        shape: BoxShape.circle,
      ),
      child: Text(
        '${page + 1}',
        style: CleverTypography.labelWeight(
          active ? FontWeight.w600 : FontWeight.w500,
        ).copyWith(
          color: active ? CleverColors.textOnInverse : CleverColors.textPrimary,
        ),
      ),
    );

    if (active) {
      return Semantics(
        button: true,
        selected: true,
        child: KeyedSubtree(key: ValueKey('pagination_page_$page'), child: circle),
      );
    }

    return Semantics(
      button: true,
      selected: false,
      child: TapFeedback.scale(
        child: GestureDetector(
          key: ValueKey('pagination_page_$page'),
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: circle,
        ),
      ),
    );
  }
}
