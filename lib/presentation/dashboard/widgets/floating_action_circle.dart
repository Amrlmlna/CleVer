import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_micro_interactions/flutter_micro_interactions.dart';
import 'package:clever/l10n/generated/app_localizations.dart';

import '../../common/widgets/tinted_asset_icon.dart';
import '../../profile/widgets/profile_stacked_sections.dart';
import '../utils/power_plus_navigation_handler.dart';
import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_dimensions.dart';
import '../../../core/theme/clever/clever_typography.dart';

/// Floating action button (Figma QuickAddNew): closed = vanilla-surface
/// circle with a plus; open = blur scrim over the shell, X toggle, and a
/// midnight menu with four section shortcuts (experience, education,
/// certification, skills) into the existing SectionEditPage flow.
class FloatingActionCircle extends ConsumerStatefulWidget {
  final StatefulNavigationShell navigationShell;
  const FloatingActionCircle({super.key, required this.navigationShell});

  @override
  ConsumerState<FloatingActionCircle> createState() =>
      _FloatingActionCircleState();
}

class _FloatingActionCircleState extends ConsumerState<FloatingActionCircle>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _rotationAnimation;

  bool _isOpen = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _rotationAnimation = Tween<double>(begin: 0, end: math.pi / 4).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggleMenu() {
    setState(() {
      _isOpen = !_isOpen;
      if (!_isOpen) {
        _controller.reverse();
      } else {
        _controller.forward();
      }
    });
  }

  void _handleSectionClick(SectionType type) {
    _toggleMenu();
    PowerPlusNavigationHandler.openSection(
      context,
      widget.navigationShell,
      type,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.bottomRight,
      children: [
        // Blur scrim: covers the whole shell while the menu is open.
        if (_isOpen)
          Positioned(
            top: -2000,
            left: -1000,
            right: -1000,
            bottom: -1000,
            child: GestureDetector(
              onTap: _toggleMenu,
              behavior: HitTestBehavior.opaque,
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                child: Container(color: CleverColors.scrim),
              ),
            ),
          ),

        // Section menu above the FAB.
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.9, end: 1).animate(animation),
              child: child,
            ),
          ),
          child: _isOpen
              ? Padding(
                  key: const ValueKey('fab_menu'),
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _SectionMenu(onSelected: _handleSectionClick),
                )
              : const SizedBox.shrink(key: ValueKey('fab_closed')),
        ),

        _buildToggle(),
      ],
    );
  }

  Widget _buildToggle() {
    return TapFeedback.scale(
      child: GestureDetector(
        onTap: _toggleMenu,
        child: Container(
          width: 58,
          height: 58,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: CleverColors.surfaceSelected,
            borderRadius: BorderRadius.circular(29),
          ),
          child: AnimatedBuilder(
            animation: _rotationAnimation,
            builder: (context, child) {
              return Transform.rotate(
                angle: _rotationAnimation.value,
                child: _isOpen
                    ? const TintedAssetIcon(
                        asset: 'assets/images/home/ic_close.png',
                        color: CleverColors.textPrimary,
                        size: 24,
                      )
                    : const TintedAssetIcon(
                        asset: 'assets/images/home/ic_add_fab.png',
                        color: CleverColors.textPrimary,
                        size: 33,
                      ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _SectionMenu extends StatelessWidget {
  final ValueChanged<SectionType> onSelected;

  const _SectionMenu({required this.onSelected});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Container(
      width: 279,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
      decoration: BoxDecoration(
        color: CleverColors.surfaceInverse,
        borderRadius: BorderRadius.circular(CleverRadius.card),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _MenuRow(
            label: l10n.experience,
            iconAsset: 'assets/images/home/ic_section_experience.png',
            onTap: () => onSelected(SectionType.experience),
          ),
          _divider(),
          _MenuRow(
            label: l10n.education,
            iconAsset: 'assets/images/home/ic_section_education.png',
            onTap: () => onSelected(SectionType.education),
          ),
          _divider(),
          _MenuRow(
            label: l10n.certifications,
            iconAsset: 'assets/images/home/ic_section_certification.png',
            onTap: () => onSelected(SectionType.certifications),
          ),
          _divider(),
          _MenuRow(
            label: l10n.skills,
            iconAsset: 'assets/images/home/ic_section_skills.png',
            onTap: () => onSelected(SectionType.skills),
            showDivider: false,
          ),
        ],
      ),
    );
  }

  Widget _divider() => Container(
        height: 1,
        color: CleverColors.textOnInverse.withValues(alpha: 0.1),
      );
}

class _MenuRow extends StatelessWidget {
  final String label;
  final String iconAsset;
  final VoidCallback onTap;
  final bool showDivider;

  const _MenuRow({
    required this.label,
    required this.iconAsset,
    required this.onTap,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    final row = Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: CleverTypography.h4.copyWith(
                color: CleverColors.textOnInverse,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: CleverSpacing.space8),
          TintedAssetIcon(
            asset: iconAsset,
            color: CleverColors.textOnInverse,
          ),
        ],
      ),
    );

    return Column(
      children: [
        TapFeedback.scale(child: GestureDetector(onTap: onTap, child: row)),
        if (showDivider)
          Container(
            height: 1,
            color: CleverColors.textOnInverse.withValues(alpha: 0.1),
          ),
      ],
    );
  }
}
