import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:clever/l10n/generated/app_localizations.dart';
import '../../auth/providers/auth_state_provider.dart';
import '../../profile/providers/profile_sync_provider.dart';
import '../../common/widgets/language_selector.dart';
import '../../../core/providers/notification_provider.dart';
import '../../../core/router/app_routes.dart';
import '../utils/account_actions.dart';

class CustomAppBar extends ConsumerWidget implements PreferredSizeWidget {
  final String? title;

  const CustomAppBar({super.key, this.title});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final photoUrl = ref.watch(userPhotoUrlProvider);
    final user = ref.watch(authStateProvider).value;

    return AppBar(
      backgroundColor: Colors.transparent,
      forceMaterialTransparency: true,
      leading: _buildLeading(context, ref),
      title: title != null
          ? Text(
              title!,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w900,
                letterSpacing: -0.5,
              ),
            )
          : null,
      centerTitle: true,
      actions: [
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 8.0),
          child: LanguageSelector(),
        ),
        const SizedBox(width: 8),
        if (user != null)
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: PopupMenuButton<String>(
              onSelected: (value) async {
                if (value == 'sync') {
                  ref.read(profileSyncProvider).initialCloudFetch(user.uid);
                } else if (value == 'logout') {
                  await ref.read(authRepositoryProvider).signOut();
                } else if (value == 'delete') {
                  AccountActions.showDeleteAccountFlow(context, ref);
                }
              },
              offset: const Offset(0, 48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              itemBuilder: (context) {
                return [
                  PopupMenuItem(
                    value: 'sync',
                    child: Row(
                      children: [
                        Icon(
                          Icons.sync,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Text(AppLocalizations.of(context)!.syncData),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'logout',
                    child: Row(
                      children: [
                        Icon(
                          Icons.logout,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Text(AppLocalizations.of(context)!.logOut),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(
                          Icons.delete_forever_rounded,
                          color: Theme.of(context).colorScheme.error,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          AppLocalizations.of(context)!.deleteAccount,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ],
                    ),
                  ),
                ];
              },
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: CircleAvatar(
                  radius: 16,
                  backgroundColor: Theme.of(
                    context,
                  ).colorScheme.surfaceContainerHighest,
                  backgroundImage: photoUrl != null
                      ? NetworkImage(photoUrl)
                      : null,
                  onBackgroundImageError: photoUrl != null
                      ? (exception, stackTrace) {
                          // Ignore image load errors (e.g. expired signed URL)
                        }
                      : null,
                  child: photoUrl == null
                      ? Icon(
                          Icons.person,
                          size: 20,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        )
                      : null,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget? _buildLeading(BuildContext context, WidgetRef ref) {
    if (title != null) {
      return BackButton(
        color: Theme.of(context).colorScheme.onSurface,
        onPressed: () {
          if (context.canPop()) {
            context.pop();
          } else {
            // If we can't pop, go to home as fallback
            context.go(AppRoutes.home);
          }
        },
      );
    }

    final unreadCount = ref.watch(unreadNotificationCountProvider);

    return Padding(
      padding: const EdgeInsets.only(left: 8.0),
      child: Center(
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            IconButton(
              icon: Icon(
                Icons.notifications_none_rounded,
                color: Theme.of(context).colorScheme.onSurface,
                size: 28,
              ),
              onPressed: () => context.push(AppRoutes.notifications),
            ),
            if (unreadCount > 0)
              Positioned(
                right: 4,
                top: 4,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.error,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: Theme.of(context).colorScheme.surface,
                      width: 1.5,
                    ),
                  ),
                  constraints: const BoxConstraints(
                    minWidth: 18,
                    minHeight: 18,
                  ),
                  child: Text(
                    unreadCount > 9 ? '9+' : '$unreadCount',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onError,
                      fontSize: 9,
                      fontWeight: FontWeight.w900,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
