import 'package:flutter/material.dart';
import 'package:clever/l10n/generated/app_localizations.dart';

import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_dimensions.dart';
import 'floating_nav_item.dart';

/// Bottom navigation (Figma 704:1165): a capsule filling the width between
/// the left gutter and the FAB (expanded by MainWrapperPage). The active tab
/// is a midnight pill; the last item's pill stretches to the capsule's
/// trailing edge when active so no dead space or page-colored seam can
/// appear next to the FAB.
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
    final careerBankActive = currentIndex == 3;

    return Container(
      height: 58,
      padding: const EdgeInsets.only(right: 27),
      decoration: BoxDecoration(
        color: CleverColors.surfaceSelected,
        borderRadius: BorderRadius.circular(CleverRadius.button),
      ),
      child: Row(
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
            expandsWhenActive: true,
          ),
          // When a non-last tab is active the trailing space stays inside
          // the capsule (after a small icon — unobtrusive); when career bank
          // is active its pill absorbs it instead.
          if (!careerBankActive) const Spacer(),
        ],
      ),
    );
  }
}
