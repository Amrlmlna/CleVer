import 'package:animations/animations.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_micro_interactions/flutter_micro_interactions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/analytics_service.dart';
import '../../../core/services/feedback_service.dart';
import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_motion.dart';
import '../../auth/providers/auth_state_provider.dart';
import '../../profile_settings/pages/profile_settings_page.dart';

/// Header avatar and the entry point to Profile Settings. Tapping morphs the
/// avatar into the full-screen page (Material container transform: the avatar
/// physically expands into the page and collapses back on close). Used by the
/// home hero TopNav and every tab page header band.
class ProfileAvatar extends ConsumerWidget {
  const ProfileAvatar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final photoUrl = ref.watch(userPhotoUrlProvider);

    return OpenContainer(
      transitionType: ContainerTransitionType.fade,
      transitionDuration: CleverMotion.sheet,
      useRootNavigator: true,
      closedColor: Colors.transparent,
      openColor: CleverColors.bgCanvas,
      closedElevation: 0,
      openElevation: 0,
      openBuilder: (context, closeContainer) =>
          ProfileSettingsPage(onClose: closeContainer),
      closedBuilder: (context, openContainer) => TapFeedback.scale(
        child: GestureDetector(
          onTap: () {
            CleverFeedback.tap();
            AnalyticsService().trackProfileSettingsOpened();
            openContainer();
          },
          child: _AvatarImage(photoUrl: photoUrl, size: 38),
        ),
      ),
    );
  }
}

class _AvatarImage extends StatelessWidget {
  final String? photoUrl;
  final double size;

  const _AvatarImage({required this.photoUrl, required this.size});

  @override
  Widget build(BuildContext context) {
    return ClipOval(
      child: SizedBox(
        width: size,
        height: size,
        child: (photoUrl != null && photoUrl!.isNotEmpty)
            ? CachedNetworkImage(
                imageUrl: photoUrl!,
                fit: BoxFit.cover,
                placeholder: (_, __) => _fallback(),
                errorWidget: (_, __, ___) => _fallback(),
              )
            : _fallback(),
      ),
    );
  }

  Widget _fallback() => Image.asset(
        'assets/images/home/avatar_fallback.png',
        fit: BoxFit.cover,
      );
}
