import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:tutorial_coach_mark/tutorial_coach_mark.dart';

import '../../../core/services/tutorial_service.dart';
import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_dimensions.dart';

enum CoachMarkCaretDirection { up, down }

TargetFocus cleverCoachMarkTarget({
  required String identify,
  required GlobalKey keyTarget,
  required List<TargetContent> contents,
}) {
  return TargetFocus(
    identify: identify,
    keyTarget: keyTarget,
    contents: contents,
    shape: ShapeLightFocus.RRect,
    // The spotlight painter uses the radius as-is, even on small targets.
    radius: CleverRadius.field,
    paddingFocus: 10,
    borderSide: const BorderSide(color: CleverColors.surfaceOnDark, width: 2),
  );
}

class DashboardTutorialFactory {
  static TutorialCoachMark create({
    required BuildContext context,
    required GlobalKey draftsKey,
    required GlobalKey profileKey,
    required Function(int) onTabTap,
    required VoidCallback onComplete,
  }) {
    final l10n = AppLocalizations.of(context)!;

    final List<TargetFocus> targets = [
      cleverCoachMarkTarget(
        identify: 'nav_drafts',
        keyTarget: draftsKey,
        contents: [
          TargetContent(
            align: ContentAlign.top,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            builder: (contentContext, controller) {
              return AnchoredCoachMarkBubble(
                targetKey: draftsKey,
                title: l10n.tutorialDraftsTitle,
                description: l10n.tutorialDraftsDesc,
                stepIndex: 0,
                totalSteps: 2,
                nextLabel: l10n.tutorialNext,
                onClose: controller.skip,
                onNext: controller.next,
              );
            },
          ),
        ],
      ),
      cleverCoachMarkTarget(
        identify: 'nav_profile',
        keyTarget: profileKey,
        contents: [
          TargetContent(
            align: ContentAlign.top,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            builder: (contentContext, controller) {
              return AnchoredCoachMarkBubble(
                targetKey: profileKey,
                title: l10n.tutorialProfileTitle,
                description: l10n.tutorialProfileDesc,
                stepIndex: 1,
                totalSteps: 2,
                nextLabel: l10n.tutorialFinish,
                onClose: controller.skip,
                onPrevious: controller.previous,
                onNext: controller.next,
              );
            },
          ),
        ],
      ),
    ];

    return TutorialCoachMark(
      targets: targets,
      onClickTarget: (target) {
        if (target.identify == 'nav_drafts') {
          onTabTap(1);
        } else if (target.identify == 'nav_profile') {
          // Profile is StatefulNavigationShell branch index 2 (Home=0, Drafts=1, Profile=2).
          onTabTap(2);
        }
      },
      colorShadow: CleverColors.surfaceInverse,
      opacityShadow: 0.64,
      pulseEnable: false,
      hideSkip: true,
      onFinish: () {
        TutorialService().markNavTutorialAsShown();
        onComplete();
      },
      onSkip: () {
        TutorialService().markNavTutorialAsShown();
        onComplete();
        return true;
      },
    );
  }
}

class AnchoredCoachMarkBubble extends StatelessWidget {
  const AnchoredCoachMarkBubble({
    super.key,
    required this.targetKey,
    required this.title,
    required this.description,
    required this.stepIndex,
    required this.totalSteps,
    required this.nextLabel,
    required this.onClose,
    required this.onNext,
    this.onPrevious,
    this.caretDirection = CoachMarkCaretDirection.down,
    this.horizontalInset = 16.0,
  });

  final GlobalKey targetKey;
  final String title;
  final String description;
  final int stepIndex;
  final int totalSteps;
  final String nextLabel;
  final VoidCallback onClose;
  final VoidCallback? onPrevious;
  final VoidCallback onNext;
  final CoachMarkCaretDirection caretDirection;
  final double horizontalInset;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        double caretCenterX = width / 2;

        final renderObj = targetKey.currentContext?.findRenderObject();
        if (renderObj is RenderBox && renderObj.hasSize) {
          final globalCenterX =
              renderObj.localToGlobal(Offset(renderObj.size.width / 2, 0)).dx;
          caretCenterX = (globalCenterX - horizontalInset).clamp(
            28.0,
            width - 28.0,
          );
        }

        return CoachMarkPopoverCard(
          title: title,
          description: description,
          stepIndex: stepIndex,
          totalSteps: totalSteps,
          nextLabel: nextLabel,
          caretCenterX: caretCenterX,
          caretDirection: caretDirection,
          onClose: onClose,
          onPrevious: onPrevious,
          onNext: onNext,
        );
      },
    );
  }
}

/// Speech-bubble coach-mark popover card matching Figma Frame 5 (`844:1763`):
/// warm header gradient wash, `×` close button, `x/y` counter, circular `<`
/// back button, dark Midnight CTA pill, and directional triangular caret.
class CoachMarkPopoverCard extends StatelessWidget {
  const CoachMarkPopoverCard({
    super.key,
    required this.title,
    required this.description,
    required this.stepIndex,
    required this.totalSteps,
    required this.nextLabel,
    required this.onClose,
    required this.onNext,
    this.onPrevious,
    this.caretCenterX,
    this.caretDirection = CoachMarkCaretDirection.down,
  });

  final String title;
  final String description;
  final int stepIndex;
  final int totalSteps;
  final String nextLabel;
  final VoidCallback onClose;
  final VoidCallback? onPrevious;
  final VoidCallback onNext;
  final double? caretCenterX;
  final CoachMarkCaretDirection caretDirection;

  static const double _caretWidth = 20;
  static const double _caretHeight = 11;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : 322.0;
        final caretX = (caretCenterX ?? (maxWidth / 2)).clamp(
          24.0,
          (maxWidth - 24.0).clamp(24.0, double.infinity),
        );

        final caretWidget = Transform.translate(
          offset: caretDirection == CoachMarkCaretDirection.up
              ? const Offset(0, 1)
              : const Offset(0, -1),
          child: SizedBox(
            height: _caretHeight,
            child: Align(
              alignment: Alignment.topLeft,
              child: Padding(
                padding: EdgeInsets.only(
                  left: (caretX - (_caretWidth / 2)).clamp(
                    0.0,
                    (maxWidth - _caretWidth).clamp(0.0, double.infinity),
                  ),
                ),
                child: CustomPaint(
                  size: const Size(_caretWidth, _caretHeight),
                  painter: caretDirection == CoachMarkCaretDirection.up
                      ? _UpCaretPainter(
                          color: Color.lerp(
                            CleverColors.surfaceOnDark,
                            CleverColors.surfaceField,
                            0.48,
                          )!,
                        )
                      : const _DownCaretPainter(
                          color: CleverColors.surfaceOnDark,
                        ),
                ),
              ),
            ),
          ),
        );

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (caretDirection == CoachMarkCaretDirection.up) caretWidget,
            Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: CleverColors.surfaceOnDark,
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: CleverColors.surfaceInverse.withValues(alpha: 0.22),
                    blurRadius: 28,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.fromLTRB(18, 18, 14, 12),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          CleverColors.surfaceField.withValues(alpha: 0.48),
                          CleverColors.surfaceOnDark.withValues(alpha: 0.0),
                        ],
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: GoogleFonts.inter(
                              fontSize: 16,
                              height: 21 / 16,
                              fontWeight: FontWeight.w600,
                              letterSpacing: -0.3,
                              color: CleverColors.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Semantics(
                          button: true,
                          label: l10n?.close ?? 'Close',
                          child: InkResponse(
                            onTap: onClose,
                            radius: 18,
                            child: const SizedBox(
                              width: 28,
                              height: 28,
                              child: Icon(
                                Icons.close_rounded,
                                size: 18,
                                color: CleverColors.textSecondary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 2, 18, 18),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          description,
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            height: 19 / 13,
                            fontWeight: FontWeight.w400,
                            color: CleverColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${stepIndex + 1}/$totalSteps',
                              style: GoogleFonts.inter(
                                fontSize: 13,
                                height: 18 / 13,
                                fontWeight: FontWeight.w600,
                                color: CleverColors.textSecondary,
                              ),
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (stepIndex > 0 && onPrevious != null) ...[
                                  Semantics(
                                    button: true,
                                    label: 'Previous',
                                    child: GestureDetector(
                                      onTap: onPrevious,
                                      child: Container(
                                        width: 36,
                                        height: 36,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: CleverColors.borderSubtle,
                                            width: CleverStrokes.hairline,
                                          ),
                                        ),
                                        child: const Icon(
                                          Icons.chevron_left_rounded,
                                          size: 20,
                                          color: CleverColors.textPrimary,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                ],
                                GestureDetector(
                                  onTap: onNext,
                                  child: Container(
                                    height: 36,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 20,
                                    ),
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: CleverColors.surfaceInverse,
                                      borderRadius: BorderRadius.circular(
                                        CleverRadius.chip,
                                      ),
                                    ),
                                    child: Text(
                                      nextLabel,
                                      style: GoogleFonts.inter(
                                        fontSize: 13,
                                        height: 18 / 13,
                                        fontWeight: FontWeight.w600,
                                        color: CleverColors.textOnDark,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (caretDirection == CoachMarkCaretDirection.down) caretWidget,
          ],
        );
      },
    );
  }
}

class _DownCaretPainter extends CustomPainter {
  const _DownCaretPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _DownCaretPainter oldDelegate) =>
      oldDelegate.color != color;
}

class _UpCaretPainter extends CustomPainter {
  const _UpCaretPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, size.height)
      ..lineTo(size.width / 2, 0)
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _UpCaretPainter oldDelegate) =>
      oldDelegate.color != color;
}
