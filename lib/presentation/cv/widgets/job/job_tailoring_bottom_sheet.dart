import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/clever/clever_colors.dart';
import '../../../../core/theme/clever/clever_dimensions.dart';
import '../../../../core/theme/clever/clever_typography.dart';
import '../../providers/cv_generation_provider.dart';
import 'package:clever/l10n/generated/app_localizations.dart';

/// Tailoring options sheet in the Clever sheet language: handle, h2 title
/// + ✕, the skill-limit slider and the two behavior switches, all on the
/// canvas surface. Options apply immediately (they live in
/// cvCreationProvider and are sent with the tailor call).
class JobTailoringBottomSheet extends ConsumerWidget {
  const JobTailoringBottomSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: CleverColors.bgCanvas,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(CleverRadius.sheet),
        ),
      ),
      builder: (context) => const JobTailoringBottomSheet(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final tailoringOptions = ref.watch(cvCreationProvider).tailoringOptions;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 16),
          Center(
            child: Container(
              width: 47,
              height: 4,
              decoration: BoxDecoration(
                color: CleverColors.surfaceInverse,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(32, 12, 20, 0),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.aiTailoringOptions,
                    style: CleverTypography.h2.copyWith(
                      color: CleverColors.textPrimary,
                    ),
                  ),
                ),
                _CloseButton(onTap: () => Navigator.of(context).pop()),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.fromLTRB(32, 0, 32, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SkillLimitSlider(
                  value: tailoringOptions.maxSkills,
                  onChanged: (val) => ref
                      .read(cvCreationProvider.notifier)
                      .setTailoringOptions(
                        tailoringOptions.copyWith(maxSkills: val),
                      ),
                ),
                const SizedBox(height: 20),
                const Divider(
                  height: 1,
                  thickness: 1,
                  color: CleverColors.borderSubtle,
                ),
                const SizedBox(height: 20),
                _OptionSwitch(
                  title: l10n.honestAiFeedback,
                  subtitle: l10n.honestAiFeedbackDesc,
                  value: tailoringOptions.strictMode,
                  onChanged: (val) => ref
                      .read(cvCreationProvider.notifier)
                      .setTailoringOptions(
                        tailoringOptions.copyWith(strictMode: val),
                      ),
                ),
                const SizedBox(height: 20),
                const Divider(
                  height: 1,
                  thickness: 1,
                  color: CleverColors.borderSubtle,
                ),
                const SizedBox(height: 20),
                _OptionSwitch(
                  title: l10n.conciseFormat,
                  subtitle: l10n.conciseFormatDesc,
                  value: tailoringOptions.conciseMode,
                  onChanged: (val) => ref
                      .read(cvCreationProvider.notifier)
                      .setTailoringOptions(
                        tailoringOptions.copyWith(conciseMode: val),
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SkillLimitSlider extends StatelessWidget {
  final int value;
  final Function(int) onChanged;

  const _SkillLimitSlider({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              l10n.maxSkills,
              style: CleverTypography.bodyStrong.copyWith(
                color: CleverColors.textPrimary,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
              decoration: BoxDecoration(
                color: CleverColors.surfaceInverse,
                borderRadius: BorderRadius.circular(CleverRadius.chip),
              ),
              child: Text(
                '$value',
                style: CleverTypography.bodySm.copyWith(
                  color: CleverColors.textOnInverse,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: CleverColors.surfaceInverse,
            inactiveTrackColor: CleverColors.surfaceSelected,
            thumbColor: CleverColors.surfaceInverse,
            overlayColor: CleverColors.surfaceInverse.withValues(alpha: 0.08),
            trackHeight: 4,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
          ),
          child: Slider(
            value: value.clamp(5, 15).toDouble(),
            min: 5,
            max: 15,
            divisions: 10,
            onChanged: (val) => onChanged(val.round()),
          ),
        ),
      ],
    );
  }
}

class _OptionSwitch extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool value;
  final Function(bool) onChanged;

  const _OptionSwitch({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: CleverTypography.bodyStrong.copyWith(
                  color: CleverColors.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: CleverTypography.bodySm.copyWith(
                  color: CleverColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        Switch(
          value: value,
          onChanged: onChanged,
          activeThumbColor: CleverColors.bgCanvas,
          activeTrackColor: CleverColors.surfaceInverse,
          inactiveThumbColor: CleverColors.borderSubtle,
          inactiveTrackColor: CleverColors.surfaceSelected,
        ),
      ],
    );
  }
}

class _CloseButton extends StatelessWidget {
  const _CloseButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: AppLocalizations.of(context)!.close,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: CleverColors.surfaceSelected,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.close_rounded,
            size: 18,
            color: CleverColors.textPrimary,
          ),
        ),
      ),
    );
  }
}
