import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../../../core/services/notification_service.dart';
import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_typography.dart';
import '../../../core/utils/custom_snackbar.dart';
import '../../../domain/entities/completed_cv.dart';
import '../../../domain/entities/job_application.dart';
import '../../common/widgets/clever/clever_button.dart';
import '../../common/widgets/clever/clever_confirm_sheet.dart';
import '../../common/widgets/clever/clever_pill.dart';
import '../../common/widgets/clever/clever_sheet.dart';
import '../providers/application_library_provider.dart';
import '../providers/completed_cv_sync_provider.dart';

String applicationStatusLabel(
  AppLocalizations l10n,
  JobApplicationStatus status,
) => switch (status) {
  JobApplicationStatus.pending => l10n.workspacePending,
  JobApplicationStatus.accepted => l10n.workspaceAccepted,
  JobApplicationStatus.rejected => l10n.workspaceRejected,
};

Color applicationStatusColor(JobApplicationStatus status) => switch (status) {
  JobApplicationStatus.pending => CleverColors.textAccent,
  JobApplicationStatus.accepted => CleverColors.textSuccess,
  JobApplicationStatus.rejected => CleverColors.textDanger,
};

IconData applicationStatusIcon(JobApplicationStatus status) => switch (status) {
  JobApplicationStatus.pending => Icons.hourglass_empty_rounded,
  JobApplicationStatus.accepted => Icons.check_circle_outline_rounded,
  JobApplicationStatus.rejected => Icons.cancel_outlined,
};

String applicationTitle(JobApplication app) => app.posting ?? app.jobTitle;

String reminderLabel(BuildContext context, DateTime date) {
  final local = date.toLocal();
  final locale = Localizations.localeOf(context).languageCode;
  return '${DateFormat('d MMM yyyy · HH:mm', locale).format(local)} ${local.timeZoneName}';
}

Future<T?> showWorkspaceSheet<T>(
  BuildContext context,
  String title,
  Widget child,
) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  backgroundColor: Colors.transparent,
  useSafeArea: true,
  builder: (sheetContext) => CleverSheet(
    child: SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        24,
        12,
        24,
        24 +
            MediaQuery.viewInsetsOf(sheetContext).bottom +
            MediaQuery.paddingOf(sheetContext).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(title, style: CleverTypography.h3)),
              IconButton(
                onPressed: () => Navigator.pop(sheetContext),
                icon: const Icon(Icons.close_rounded),
                tooltip: MaterialLocalizations.of(
                  sheetContext,
                ).closeButtonTooltip,
              ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    ),
  ),
);

Future<bool> runWorkspaceMutation(
  BuildContext context,
  Future<void> Function() action,
) async {
  try {
    await action();
    return true;
  } catch (_) {
    if (context.mounted) {
      CustomSnackBar.showError(
        context,
        AppLocalizations.of(context)!.workspaceUpdateFailed,
      );
    }
    return false;
  }
}

Future<void> showApplicationStatus(
  BuildContext context,
  WidgetRef ref,
  JobApplication app,
) async {
  final l10n = AppLocalizations.of(context)!;
  final result = await showWorkspaceSheet<Object>(
    context,
    l10n.workspaceStatus,
    Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(applicationTitle(app), style: CleverTypography.bodyStrong),
        Text(l10n.workspaceSharedStatus(app.pdfIds.length)),
        const SizedBox(height: 12),
        for (final choice in JobApplicationStatus.values)
          ListTile(
            leading: Icon(
              applicationStatusIcon(choice),
              color: applicationStatusColor(choice),
            ),
            title: Text(applicationStatusLabel(l10n, choice)),
            trailing: app.status == choice ? const Icon(Icons.check) : null,
            onTap: () => Navigator.pop(context, choice),
          ),
        if (app.status == JobApplicationStatus.pending) ...[
          const Divider(height: 16),
          ListTile(
            leading: Icon(
              app.reminderAt == null
                  ? Icons.notifications_active_outlined
                  : Icons.notifications_active_rounded,
              color: CleverColors.textLink,
            ),
            title: Text(
              app.reminderAt == null
                  ? l10n.workspaceReminderSet
                  : l10n.workspaceReminderScheduled,
            ),
            subtitle: app.reminderAt == null
                ? null
                : Text(reminderLabel(context, app.reminderAt!)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.pop(context, 'reminder'),
          ),
        ],
      ],
    ),
  );
  if (!context.mounted || result == null) return;
  if (result == 'reminder') {
    await showApplicationReminder(context, ref, app);
    return;
  }
  final status = result as JobApplicationStatus;
  if (status == app.status) return;
  await runWorkspaceMutation(
    context,
    () => ref.read(applicationLibraryProvider.notifier).updateApplication(app, {
      'status': status.name,
    }),
  );
}

Future<void> showApplicationActions(
  BuildContext context,
  WidgetRef ref,
  JobApplication app,
) async {
  final l10n = AppLocalizations.of(context)!;
  final choice = await showWorkspaceSheet<String>(
    context,
    applicationTitle(app),
    Column(
      children: [
        ListTile(
          leading: Icon(applicationStatusIcon(app.status)),
          title: Text(applicationStatusLabel(l10n, app.status)),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.pop(context, 'status'),
        ),
        if (app.status == JobApplicationStatus.pending)
          ListTile(
            leading: const Icon(Icons.notifications_outlined),
            title: Text(
              app.reminderAt == null
                  ? l10n.workspaceReminderSet
                  : l10n.workspaceReminderScheduled,
            ),
            subtitle: app.reminderAt == null
                ? null
                : Text(reminderLabel(context, app.reminderAt!)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.pop(context, 'reminder'),
          ),
        ListTile(
          leading: const Icon(Icons.delete_outline),
          title: Text(l10n.workspaceDeleteApplication),
          onTap: () => Navigator.pop(context, 'delete'),
        ),
      ],
    ),
  );
  if (!context.mounted) return;
  switch (choice) {
    case 'status':
      await showApplicationStatus(context, ref, app);
    case 'reminder':
      await showApplicationReminder(context, ref, app);
    case 'delete':
      final confirmed = await CleverConfirmSheet.show(
        context,
        title: l10n.workspaceDeleteApplication,
        message: l10n.workspaceDeleteApplicationHelp,
        confirmLabel: l10n.delete,
      );
      if (confirmed == true && context.mounted) {
        await runWorkspaceMutation(
          context,
          () => ref.read(applicationLibraryProvider.notifier).remove(app),
        );
      }
  }
}

Future<void> showRecordApplication(
  BuildContext context,
  WidgetRef ref,
  CompletedCV pdf,
  List<JobApplication> existing, {
  bool forceNew = false,
  ValueChanged<String>? onRecorded,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final id = const Uuid().v4();
  final recordedId = await showWorkspaceSheet<String>(
    context,
    l10n.workspaceRecord,
    _ApplicationForm(
      pdf: pdf,
      id: id,
      existing: forceNew ? const [] : existing,
    ),
  );
  if (recordedId != null && context.mounted) onRecorded?.call(recordedId);
}

class _ApplicationForm extends ConsumerStatefulWidget {
  const _ApplicationForm({
    required this.pdf,
    required this.id,
    required this.existing,
  });

  final CompletedCV pdf;
  final String id;
  final List<JobApplication> existing;

  @override
  ConsumerState<_ApplicationForm> createState() => _ApplicationFormState();
}

class _ApplicationFormState extends ConsumerState<_ApplicationForm> {
  final _posting = TextEditingController();
  DateTime _date = DateTime.now();
  bool _busy = false;
  bool _chooseExisting = false;

  Future<void> _submit([JobApplication? app]) async {
    if (_busy) return;
    setState(() => _busy = true);
    final notifier = ref.read(applicationLibraryProvider.notifier);
    final ok = await runWorkspaceMutation(context, () async {
      await ref.read(completedCVSyncProvider).syncCVNow(widget.pdf);
      if (app == null) {
        await notifier.create(
          widget.id,
          widget.pdf.id,
          DateFormat('yyyy-MM-dd').format(_date),
          _posting.text.trim(),
        );
      } else {
        await notifier.updateApplication(app, {'pdfId': widget.pdf.id});
      }
    });
    if (!mounted) return;
    if (ok) {
      Navigator.pop(context, app == null ? widget.id : null);
    } else {
      setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    _posting.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          [
            widget.pdf.jobTitle,
            if (widget.pdf.company?.isNotEmpty == true) widget.pdf.company!,
          ].join(' · '),
          style: CleverTypography.bodyStrong,
        ),
        const SizedBox(height: 12),
        if (_chooseExisting) ...[
          for (final app in widget.existing)
            ListTile(
              title: Text(applicationTitle(app)),
              subtitle: Text(
                '${applicationStatusLabel(l10n, app.status)} · ${app.submittedOn}',
              ),
              enabled: !_busy,
              onTap: () => _submit(app),
            ),
        ] else ...[
          ListTile(
            leading: const Icon(Icons.calendar_today_outlined),
            title: Text(l10n.workspaceSubmitted),
            subtitle: Text(
              MaterialLocalizations.of(context).formatMediumDate(_date),
            ),
            onTap: _busy
                ? null
                : () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: _date,
                      firstDate: DateTime(2000),
                      lastDate: DateTime.now(),
                    );
                    if (date != null && mounted) setState(() => _date = date);
                  },
          ),
          TextField(
            controller: _posting,
            maxLength: 150,
            enabled: !_busy,
            decoration: InputDecoration(
              labelText: l10n.workspacePosting,
              counterText: '',
            ),
          ),
          const SizedBox(height: 16),
          CleverButton(
            label: l10n.workspaceSent,
            height: 48,
            busy: _busy,
            onTap: () => _submit(),
          ),
          if (widget.existing.isNotEmpty)
            TextButton(
              onPressed: _busy
                  ? null
                  : () => setState(() => _chooseExisting = true),
              child: Text(l10n.workspaceAttach),
            ),
        ],
      ],
    );
  }
}

Future<void> showApplicationReminder(
  BuildContext context,
  WidgetRef ref,
  JobApplication app,
) async {
  final l10n = AppLocalizations.of(context)!;
  if (app.reminderAt != null) {
    final choice = await showWorkspaceSheet<String>(
      context,
      l10n.workspaceReminderScheduled,
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(reminderLabel(context, app.reminderAt!)),
          const SizedBox(height: 16),
          CleverButton(
            label: l10n.workspaceReminderEdit,
            height: 48,
            onTap: () => Navigator.pop(context, 'edit'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, 'cancel'),
            child: Text(l10n.workspaceReminderCancel),
          ),
        ],
      ),
    );
    if (!context.mounted || choice == null) return;
    if (choice == 'cancel') {
      await runWorkspaceMutation(
        context,
        () => ref.read(applicationLibraryProvider.notifier).updateApplication(
          app,
          {'reminder': null},
        ),
      );
      return;
    }
  }
  if (!context.mounted) return;
  final date = await showWorkspaceSheet<DateTime>(
    context,
    l10n.workspaceReminderSet,
    _ReminderForm(app: app),
  );
  if (date == null || !context.mounted) return;
  final notifier = ref.read(applicationLibraryProvider.notifier);
  final ok = await runWorkspaceMutation(context, () async {
    final zone = await AwesomeNotifications().getLocalTimeZoneIdentifier();
    await notifier.updateApplication(app, {
      'reminder': {'at': date.millisecondsSinceEpoch, 'timeZone': zone},
    });
  });
  if (ok && context.mounted) {
    final locale = Localizations.localeOf(context).languageCode;
    if (await AwesomeNotifications().isNotificationAllowed()) {
      await NotificationService.syncApplicationReminderDevice(locale);
    } else if (context.mounted) {
      final allow = await CleverConfirmSheet.show(
        context,
        title: l10n.workspaceReminderPermission,
        message: l10n.workspaceReminderPermissionHelp,
        confirmLabel: l10n.workspaceReminderPermission,
      );
      if (allow == true && context.mounted)
        await NotificationService.syncApplicationReminderDevice(
          locale,
          askPermission: true,
        );
    }
  }
}

class _ReminderForm extends StatefulWidget {
  const _ReminderForm({required this.app});
  final JobApplication app;

  @override
  State<_ReminderForm> createState() => _ReminderFormState();
}

class _ReminderFormState extends State<_ReminderForm> {
  late DateTime _date = widget.app.reminderAt?.toLocal() ?? _fromToday(3);
  int? _preset;

  DateTime _fromToday(int days) {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day + days, 9);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final material = MaterialLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(applicationTitle(widget.app), style: CleverTypography.bodyStrong),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            CleverPill(
              label: l10n.workspaceInThreeDays,
              selected: _preset == 3,
              onTap: () => setState(() {
                _preset = 3;
                _date = _fromToday(3);
              }),
            ),
            CleverPill(
              label: l10n.workspaceInOneWeek,
              selected: _preset == 7,
              onTap: () => setState(() {
                _preset = 7;
                _date = _fromToday(7);
              }),
            ),
          ],
        ),
        ListTile(
          leading: const Icon(Icons.calendar_today_outlined),
          title: Text(l10n.workspaceChooseDate),
          subtitle: Text(material.formatMediumDate(_date)),
          onTap: () async {
            final now = DateTime.now();
            final day = await showDatePicker(
              context: context,
              initialDate: _date.isAfter(now) ? _date : now,
              firstDate: now,
              lastDate: DateTime(now.year + 5, 12, 31),
            );
            if (day != null && mounted)
              setState(() {
                _preset = null;
                _date = DateTime(
                  day.year,
                  day.month,
                  day.day,
                  _date.hour,
                  _date.minute,
                );
              });
          },
        ),
        ListTile(
          leading: const Icon(Icons.schedule),
          title: Text(l10n.workspaceChooseTime),
          subtitle: Text(
            '${material.formatTimeOfDay(TimeOfDay.fromDateTime(_date))} ${_date.timeZoneName}',
          ),
          onTap: () async {
            final time = await showTimePicker(
              context: context,
              initialTime: TimeOfDay.fromDateTime(_date),
            );
            if (time != null && mounted)
              setState(
                () => _date = DateTime(
                  _date.year,
                  _date.month,
                  _date.day,
                  time.hour,
                  time.minute,
                ),
              );
          },
        ),
        if (!_date.isAfter(DateTime.now()))
          Text(
            l10n.workspaceFutureTime,
            style: const TextStyle(color: CleverColors.textDanger),
          ),
        CleverButton(
          label: l10n.workspaceReminderSave,
          height: 48,
          onTap: _date.isAfter(DateTime.now())
              ? () => Navigator.pop(context, _date)
              : null,
        ),
      ],
    );
  }
}
