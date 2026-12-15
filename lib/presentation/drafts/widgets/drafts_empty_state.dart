import 'package:flutter/material.dart';

import '../../../../core/theme/clever/clever_colors.dart';
import '../../../../core/theme/clever/clever_typography.dart';
import '../../common/widgets/clever/clever_scroll_fade.dart';

/// The drafts-page empty state, from the same art family as the home
/// recent-PDFs one: illustration + h4 title + optional label subtitle.
class DraftsEmptyState extends StatelessWidget {
  const DraftsEmptyState({super.key, required this.title, this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          24,
          24,
          24,
          CleverScrollFade.bottomFadeHeight(context),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/images/empty_drafts_folder.png',
              excludeFromSemantics: true,
              width: 190,
              fit: BoxFit.contain,
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: CleverTypography.h4.copyWith(
                color: CleverColors.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 4),
              Text(
                subtitle!,
                style: CleverTypography.label.copyWith(
                  color: CleverColors.textPrimary,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
