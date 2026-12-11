import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_micro_interactions/flutter_micro_interactions.dart';
import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/notification_provider.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/services/notification_controller.dart';
import '../../../core/services/notification_service.dart';
import '../../../core/services/permission_service.dart';
import '../../../domain/entities/notification_entity.dart';
import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_dimensions.dart';
import '../../../core/theme/clever/clever_typography.dart';
import '../../../core/utils/relative_time_formatter.dart';
import '../../common/widgets/clever_page_scaffold.dart';
import '../../common/widgets/clever/clever_pill.dart';
import '../../common/widgets/tinted_asset_icon.dart';
import '../../drafts/providers/application_library_provider.dart';
import '../../drafts/widgets/application_sheets.dart';
import 'dart:convert';

/// Notifications page (Figma 738:1215): band header, semua/belum dibaca
/// chips, unread/read cards, "baca semua". Data stays the existing local
/// FCM history (SharedPreferences) — pushes keep arriving as today.
class NotificationPage extends ConsumerStatefulWidget {
  const NotificationPage({super.key});

  @override
  ConsumerState<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends ConsumerState<NotificationPage> {
  bool _showUnreadOnly = false;
  bool? _pushAllowed;
  bool _openingSettings = false;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _refresh);
    WidgetsBinding.instance.addPostFrameCallback((_) => _refresh());
  }

  Future<void> _refresh() async {
    if (!mounted) return;
    unawaited(ref.read(applicationLibraryProvider.notifier).refresh());
    try {
      final allowed = await AwesomeNotifications().isNotificationAllowed();
      if (!mounted) return;
      setState(() => _pushAllowed = allowed);
      if (_openingSettings && allowed) {
        await NotificationService.syncApplicationReminderDevice(
          Localizations.localeOf(context).languageCode,
        );
      }
      _openingSettings = false;
    } catch (_) {
      // The in-app inbox works on platforms without device notifications.
    }
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final notifications = ref.watch(notificationProvider);
    final tracking = ref.watch(applicationLibraryProvider);
    final library = tracking.value;
    final reminders = (library?.notifications ?? [])
        .where((item) => !_showUnreadOnly || !item.isRead)
        .toList();
    final upcoming =
        (library?.applications ?? [])
            .where((app) => !_showUnreadOnly && app.reminderAt != null)
            .toList()
          ..sort((a, b) => a.reminderAt!.compareTo(b.reminderAt!));
    final filtered = _showUnreadOnly
        ? notifications.where((n) => !n.isRead).toList()
        : notifications;
    final unreadCount = ref.watch(unreadNotificationCountProvider);

    return CleverPageScaffold(
      title: l10n.notifications,
      showBack: true,
      scrollable: true,
      contentPadding: const EdgeInsets.fromLTRB(
        CleverSpacing.space24,
        CleverSpacing.space24,
        CleverSpacing.space24,
        CleverSpacing.space40,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              CleverPill(
                label: l10n.notifChipAll,
                selected: !_showUnreadOnly,
                onTap: () => setState(() => _showUnreadOnly = false),
              ),
              const SizedBox(width: 14),
              CleverPill(
                label: l10n.notifChipUnread,
                selected: _showUnreadOnly,
                onTap: () => setState(() => _showUnreadOnly = true),
              ),
            ],
          ),
          if (unreadCount > 0 && !_showUnreadOnly)
            Padding(
              padding: const EdgeInsets.only(top: CleverSpacing.space24),
              child: Align(
                alignment: Alignment.centerRight,
                child: TapFeedback.scale(
                  child: GestureDetector(
                    onTap: () async {
                      ref.read(notificationProvider.notifier).markAllAsRead();
                      if (library?.notifications.any((item) => !item.isRead) ==
                          true) {
                        await runWorkspaceMutation(
                          context,
                          ref
                              .read(applicationLibraryProvider.notifier)
                              .markAllRead,
                        );
                      }
                    },
                    child: Text(
                      l10n.notifMarkAllRead,
                      style: CleverTypography.bodyStrong.copyWith(
                        color: CleverColors.textPrimary,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          const SizedBox(height: CleverSpacing.space24),
          if (tracking.hasError)
            TextButton(
              onPressed: _refresh,
              child: Text(l10n.workspaceStatusUnavailable),
            ),
          if (_pushAllowed == false && upcoming.isNotEmpty)
            Card(
              child: ListTile(
                leading: const Icon(Icons.notifications_off_outlined),
                title: Text(l10n.workspaceReminderPermission),
                subtitle: Text(l10n.workspaceReminderPermissionHelp),
                onTap: () async {
                  _openingSettings = true;
                  if (!await PermissionService.openSettings())
                    _openingSettings = false;
                },
              ),
            ),
          if (reminders.isNotEmpty || upcoming.isNotEmpty) ...[
            Text(l10n.workspaceReminders, style: CleverTypography.h4),
            const SizedBox(height: 8),
            for (final reminder in reminders)
              Card(
                color: CleverColors.surfaceRaised,
                child: ListTile(
                  leading: Icon(
                    Icons.notifications_active_outlined,
                    color: reminder.isRead
                        ? CleverColors.textSecondary
                        : CleverColors.textAccent,
                  ),
                  title: Text(l10n.workspaceReminderDue),
                  subtitle: Text(
                    [
                      if (library?.applications
                              .where((app) => app.id == reminder.applicationId)
                              .firstOrNull
                          case final app?)
                        [
                          app.jobTitle,
                          if (app.company?.isNotEmpty == true) app.company!,
                        ].join(' · '),
                      formatRelativeTime(reminder.createdAt, l10n),
                    ].join('\n'),
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () async {
                    await runWorkspaceMutation(
                      context,
                      () => ref
                          .read(applicationLibraryProvider.notifier)
                          .markRead(reminder.id),
                    );
                    if (context.mounted)
                      context.push(
                        AppRoutes.applicationFor(reminder.applicationId),
                      );
                  },
                ),
              ),
            for (final app in upcoming)
              Card(
                color: CleverColors.surfaceRaised,
                child: ListTile(
                  leading: const Icon(Icons.calendar_today_outlined),
                  title: Text(app.jobTitle),
                  subtitle: Text(
                    [
                      if (app.company?.isNotEmpty == true) app.company!,
                      reminderLabel(context, app.reminderAt!),
                    ].join(' · '),
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => showApplicationReminder(context, ref, app),
                ),
              ),
            const SizedBox(height: 16),
          ],
          if (filtered.isEmpty && reminders.isEmpty && upcoming.isEmpty)
            const _EmptyState()
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (filtered.isNotEmpty) ...[
                  Text(l10n.workspaceActivity, style: CleverTypography.h4),
                  const SizedBox(height: 8),
                ],
                for (final notification in filtered)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: _NotificationCard(notification: notification),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _NotificationCard extends ConsumerWidget {
  final NotificationEntity notification;

  const _NotificationCard({required this.notification});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final isRead = notification.isRead;

    return Opacity(
      opacity: isRead ? 0.6 : 1,
      child: TapFeedback.scale(
        child: GestureDetector(
          onTap: () {
            ref.read(notificationProvider.notifier).markAsRead(notification.id);
            final payload = notification.payload;
            if (payload != null) {
              try {
                final data = jsonDecode(payload);
                if (data is Map<String, dynamic>)
                  unawaited(NotificationController.handleFcmTap(data));
              } on FormatException {
                // An older notification may have no readable destination.
              }
            }
          },
          child: Container(
            padding: const EdgeInsets.only(
              left: 27,
              right: 14,
              top: 20,
              bottom: 20,
            ),
            decoration: BoxDecoration(
              color: CleverColors.surfaceSelected,
              borderRadius: BorderRadius.circular(CleverRadius.card),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TintedAssetIcon(
                  asset: isRead
                      ? 'assets/images/home/ic_bell_plain.png'
                      : 'assets/images/home/ic_bell_ringing.png',
                  color: CleverColors.textPrimary,
                ),
                const SizedBox(width: 23),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        (notification.title == null ||
                                notification.title!.isEmpty)
                            ? l10n.notificationNew
                            : notification.title!,
                        style: CleverTypography.bodyStrong.copyWith(
                          color: CleverColors.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 9),
                      if (notification.body.isNotEmpty)
                        Opacity(
                          opacity: 0.8,
                          child: Text(
                            notification.body,
                            style: CleverTypography.label.copyWith(
                              color: CleverColors.textPrimary,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Opacity(
                  opacity: 0.62,
                  child: Text(
                    formatRelativeTime(notification.timestamp, l10n),
                    style: CleverTypography.label.copyWith(
                      color: CleverColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      children: [
        Image.asset(
          'assets/images/home/empty_notifications.png',
          width: 190,
          cacheWidth: 570,
          fit: BoxFit.contain,
        ),
        const SizedBox(height: 16),
        Text(
          l10n.notifEmptyTitle,
          style: CleverTypography.h4.copyWith(color: CleverColors.textPrimary),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.notifEmptySubtitle,
          style: CleverTypography.label.copyWith(
            color: CleverColors.textPrimary,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
