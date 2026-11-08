import 'package:flutter/material.dart';
import 'package:clever/l10n/generated/app_localizations.dart';

import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_dimensions.dart';
import 'floating_nav_item.dart';

/// Bottom navigation (Figma 704:1165): hugging capsule with the active tab
/// as a midnight pill (icon + label) and icon-only inactive items.
class FloatingNavbarCapsule extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTabTap;
  final GlobalKey draftsKey;
  final GlobalKey profileKey;

  const FloatingNavbarCapsule({
    super.key,
    required this.currentIndex,
    required this.onTabTap,
    required this.draftsKey,
    required this.profileKey,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    // Fills the width between the left gutter and the FAB (the wrapper in
    // MainWrapperPage expands it) so no page content bleeds through the
    // seam regardless of which tab is active. Items hug the left; the
    // FittedBox only scales down if the active pill overflows.
    return Container(
      height: 58,
      padding: const EdgeInsets.only(right: 15),
      decoration: BoxDecoration(
        color: CleverColors.surfaceSelected,
        borderRadius: BorderRadius.circular(CleverRadius.button),
      ),
      child: Align(
        alignment: Alignment.centerLeft,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              FloatingNavItem(
                index: 0,
                iconAsset: 'assets/images/home/ic_nav_home_active.png',
                label: l10n.home,
                currentIndex: currentIndex,
                onTap: () => onTabTap(0),
              ),
              const SizedBox(width: CleverSpacing.space12),
              FloatingNavItem(
                index: 1,
                iconAsset: 'assets/images/home/ic_nav_draft.png',
                label: l10n.myDrafts,
                currentIndex: currentIndex,
                onTap: () => onTabTap(1),
                itemKey: draftsKey,
              ),
              const SizedBox(width: CleverSpacing.space12),
              FloatingNavItem(
                index: 3,
                iconAsset: 'assets/images/home/ic_nav_career_bank.png',
                label: l10n.navCareerBank,
                currentIndex: currentIndex,
                onTap: () => onTabTap(3),
                itemKey: profileKey,
                activePaddingRight: 4,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
