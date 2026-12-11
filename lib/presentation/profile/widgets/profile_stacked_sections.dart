import 'package:flutter/material.dart';
import '../../../core/theme/clever/clever_typography.dart';
import '../models/profile_section_data.dart';
import '../pages/section_edit_page.dart';
import 'section_card.dart';

export '../models/profile_section_data.dart' show SectionType;

class ProfileStackedSections extends StatelessWidget {
  final List<ProfileSectionData> sections;
  final int experienceCount;
  final String experienceLabel;

  const ProfileStackedSections({
    super.key,
    required this.sections,
    required this.experienceCount,
    required this.experienceLabel,
  });

  @override
  Widget build(BuildContext context) {
    const double overlapAmount = 48.0;
    final int total = sections.length;

    return Column(
      children: List.generate(total, (i) {
        final section = sections[i];
        final bool isLast = i == total - 1;
        final double bottomOverlap = isLast ? 0.0 : overlapAmount;

        final card = ProfileSectionCard(
          title: section.title,
          icon: section.icon,
          backgroundColor: section.bgColor,
          textColor: section.textColor,
          iconBgColor: section.iconBgColor,
          iconColor: section.iconColor,
          bottomOverlap: bottomOverlap,
          onTap: () => SectionEditPage.push(context, section),
          bottomContent: isLast
              ? Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned(
                      right: -30,
                      bottom: -20,
                      child: Icon(
                        Icons.work_outline,
                        size: 160,
                        color: section.textColor.withValues(alpha: 0.12),
                      ),
                    ),
                    Align(
                      alignment: const Alignment(-1.0, -0.6),
                      child: Padding(
                        padding: const EdgeInsets.only(top: 16.0, right: 60.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              experienceCount.toString(),
                              style: CleverTypography.count.copyWith(
                                color: section.textColor,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              experienceLabel.toLowerCase(),
                              style: CleverTypography.bodyStrong.copyWith(
                                color: section.textColor.withValues(alpha: 0.8),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                )
              : null,
        );

        if (isLast) {
          return Expanded(child: card);
        }

        return SizedBox(
          height: 80.0,
          child: OverflowBox(
            maxHeight: 80.0 + overlapAmount,
            alignment: Alignment.topCenter,
            child: card,
          ),
        );
      }),
    );
  }
}
