import 'package:flutter/material.dart';
import 'package:clever/l10n/generated/app_localizations.dart';

import '../../../core/services/feedback_service.dart';
import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_dimensions.dart';
import 'floating_nav_item.dart';

/// Bottom navigation (Figma 704:1165): capsule with the active tab as a
/// midnight pill (icon + label) and icon-only inactive items. When career
/// bank (the last item) is active, its pill expands to the capsule's right
/// edge so no untoggled capsule color remains on the right side.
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
    final careerBankActive = currentIndex == 2;

    return Container(
      height: 58,
      decoration: BoxDecoration(
        color: CleverColors.surfaceSelected,
        borderRadius: BorderRadius.circular(CleverRadius.button),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          FloatingNavItem(
            index: 0,
            iconAsset: 'assets/images/home/ic_nav_home_active.png',
            label: l10n.home,
            currentIndex: currentIndex,
            onTap: () {
              if (currentIndex != 0) CleverFeedback.selection();
              onTabTap(0);
            },
          ),
          const SizedBox(width: 8),
          FloatingNavItem(
            index: 1,
            iconAsset: 'assets/images/home/ic_nav_draft.png',
            label: l10n.myDrafts,
            currentIndex: currentIndex,
            onTap: () {
              if (currentIndex != 1) CleverFeedback.selection();
              onTabTap(1);
            },
            itemKey: draftsKey,
          ),
          const SizedBox(width: 8),
          if (careerBankActive)
            Expanded(
              child: FloatingNavItem(
                index: 2,
                iconAsset: 'assets/images/home/ic_nav_career_bank.png',
                label: l10n.navCareerBank,
                currentIndex: currentIndex,
                onTap: () {
                  if (currentIndex != 2) CleverFeedback.selection();
                  onTabTap(2);
                },
                itemKey: profileKey,
                activePadding: const EdgeInsets.only(
                  left: 14,
                  right: 14,
                  top: 18,
                  bottom: 16,
                ),
              ),
            )
          else
            FloatingNavItem(
              index: 2,
              iconAsset: 'assets/images/home/ic_nav_career_bank.png',
              label: l10n.navCareerBank,
              currentIndex: currentIndex,
              onTap: () {
                if (currentIndex != 2) CleverFeedback.selection();
                onTabTap(2);
              },
              itemKey: profileKey,
            ),
        ],
      ),
    );
  }
}
