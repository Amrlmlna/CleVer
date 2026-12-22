import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_micro_interactions/flutter_micro_interactions.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/services/analytics_service.dart';
import '../../../core/services/feedback_service.dart';
import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_typography.dart';
import '../../auth/utils/auth_guard.dart';

/// Two unclipped 4th-wall-breaking Studio Cards ("buat cv" & "surat lamaran")
/// matching approved Figma `Home Redesign + Surat Lamaran (v3.0)` (`975:2465`).
class HomeStudioCardsRow extends StatelessWidget {
  const HomeStudioCardsRow({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: _StudioActionCard(
              title: l10n.createCV,
              subtitle: l10n.homeStudioCreateCvSub,
              innerArt: Positioned(
                top: 10,
                left: 0,
                right: 0,
                child: Center(
                  child: Transform.rotate(
                    angle: -0.04,
                    child: Image.asset(
                      'assets/images/home/cv-paper.png',
                      width: 108,
                      cacheWidth: 320,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
              breakoutArt: Positioned(
                top: -14,
                right: -6,
                child: IgnorePointer(
                  child: Image.asset(
                    'assets/images/home/sticker-paperclip.png',
                    width: 58,
                    cacheWidth: 180,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              onTap: AuthGuard.protected(
                context,
                () {
                  CleverFeedback.tap();
                  AnalyticsService().trackEvent(
                    'home_studio_card_tapped',
                    properties: {'card': 'cv'},
                  );
                  context.push(AppRoutes.createJobInput);
                },
                featureTitle: l10n.authWallCreateCV,
                featureDescription: l10n.authWallCreateCVDesc,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _StudioActionCard(
              title: l10n.homeStudioCoverLetterTitle,
              subtitle: l10n.homeStudioCoverLetterSub,
              badgeLabel: l10n.homeBadgeNew,
              innerArt: const SizedBox.shrink(),
              breakoutArt: Positioned(
                top: -12,
                right: -10,
                child: IgnorePointer(
                  child: SizedBox(
                    width: 128,
                    height: 128,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Positioned(
                          top: 0,
                          right: 0,
                          child: Image.asset(
                            'assets/images/home/send.png',
                            width: 112,
                            cacheWidth: 320,
                            fit: BoxFit.contain,
                          ),
                        ),
                        Positioned(
                          top: 50,
                          left: 4,
                          child: Image.asset(
                            'assets/images/home/sticker-pencil.png',
                            width: 54,
                            cacheWidth: 180,
                            fit: BoxFit.contain,
                          ),
                        ),
                        // Seamless Milk depth veil softening lower edge into card
                        Positioned(
                          left: 0,
                          right: 10,
                          bottom: 4,
                          height: 46,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  CleverColors.surfaceRaised.withValues(
                                    alpha: 0,
                                  ),
                                  CleverColors.surfaceRaised.withValues(
                                    alpha: 0.72,
                                  ),
                                  CleverColors.surfaceRaised,
                                ],
                                stops: const [0.0, 0.58, 1.0],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              onTap: AuthGuard.protected(
                context,
                () {
                  CleverFeedback.tap();
                  AnalyticsService().trackEvent(
                    'home_studio_card_tapped',
                    properties: {'card': 'cover_letter'},
                  );
                  context.push(AppRoutes.coverLetterSetup);
                },
                featureTitle: l10n.coverLetterTitle,
                featureDescription: l10n.coverLetterSetupSubtitle,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StudioActionCard extends StatelessWidget {
  const _StudioActionCard({
    required this.title,
    required this.subtitle,
    required this.innerArt,
    required this.breakoutArt,
    required this.onTap,
    this.badgeLabel,
  });

  final String title;
  final String subtitle;
  final String? badgeLabel;
  final Widget innerArt;
  final Widget breakoutArt;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TapFeedback.scale(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          height: 196,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // Clipped Milk card body + seamless depth veil
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: CleverColors.surfaceRaised,
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: CleverColors.borderSubtle),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x0F282B4A),
                        blurRadius: 16,
                        offset: Offset(0, 6),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(28),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        innerArt,
                        // Seamless Milk depth veil integrating inner art into card base
                        Positioned(
                          left: 0,
                          right: 0,
                          top: 72,
                          bottom: 0,
                          child: IgnorePointer(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    CleverColors.surfaceRaised.withValues(
                                      alpha: 0,
                                    ),
                                    CleverColors.surfaceRaised.withValues(
                                      alpha: 0.86,
                                    ),
                                    CleverColors.surfaceRaised,
                                  ],
                                  stops: const [0.0, 0.42, 0.72],
                                ),
                              ),
                            ),
                          ),
                        ),
                        if (badgeLabel != null)
                          Positioned(
                            top: 14,
                            left: 14,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: CleverColors.surfaceSuccess,
                                borderRadius: BorderRadius.circular(99),
                              ),
                              child: Text(
                                badgeLabel!,
                                style: CleverTypography.micro.copyWith(
                                  color: CleverColors.textSuccess,
                                ),
                              ),
                            ),
                          ),
                        Positioned(
                          left: 16,
                          right: 14,
                          bottom: 16,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      title,
                                      style: CleverTypography.h4.copyWith(
                                        color: CleverColors.textPrimary,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      subtitle,
                                      style: CleverTypography.caption.copyWith(
                                        color: CleverColors.textSecondary,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                width: 34,
                                height: 34,
                                decoration: const BoxDecoration(
                                  color: CleverColors.surfaceInverse,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.arrow_forward_rounded,
                                  size: 18,
                                  color: CleverColors.textOnInverse,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              // Unclipped 4th-wall sticker breaking the card border
              breakoutArt,
            ],
          ),
        ),
      ),
    );
  }
}
