import 'dart:async';
import 'dart:ui' show FlutterView;

import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/router/clever_route_transitions.dart';
import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_typography.dart';
import '../../../core/utils/relative_time_formatter.dart';
import '../../../domain/entities/completed_cv.dart';
import '../../../domain/entities/cv_data.dart';
import '../../../domain/entities/job_application.dart';
import '../../../domain/entities/job_input.dart';
import '../../../domain/entities/tailored_cv_result.dart';
import '../../common/widgets/clever/clever_button.dart';
import '../../common/widgets/clever/clever_confirm_sheet.dart';
import '../../common/widgets/clever/clever_scroll_fade.dart';
import '../../common/widgets/clever_page_scaffold.dart';
import '../../common/widgets/notification_bell_button.dart';
import '../../common/widgets/profile_avatar.dart';
import '../../cv/providers/cv_generation_provider.dart';
import '../../home/providers/paywall_provider.dart';
import '../../paywall/widgets/export_pro_prompt_dialog.dart';
import '../providers/application_library_provider.dart';
import '../providers/completed_cv_provider.dart';
import '../providers/completed_cv_sync_provider.dart';
import '../providers/draft_provider.dart';
import '../providers/draft_sync_provider.dart';
import '../providers/workspace_provider.dart';
import '../../cover_letter/pages/cover_letter_setup_page.dart';
import '../../cover_letter/providers/cover_letter_provider.dart';
import '../../cover_letter/utils/cover_letter_actions.dart';
import '../widgets/application_sheets.dart';
import '../widgets/draft_folder_pocket.dart';
import '../widgets/drafts_empty_state.dart';
import '../widgets/workspace_pdf_row.dart';

class DraftsPage extends ConsumerStatefulWidget {
  const DraftsPage({super.key});

  @override
  ConsumerState<DraftsPage> createState() => _DraftsPageState();
}

class _DraftsPageState extends ConsumerState<DraftsPage>
    with WidgetsBindingObserver {
  final _searchFocus = FocusNode();
  late FlutterView _view;
  bool _keyboardWasVisible = false;
  String _query = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _view = View.of(context);
    _keyboardWasVisible = _view.viewInsets.bottom > 0;
  }

  @override
  void didChangeMetrics() {
    final keyboardIsVisible = _view.viewInsets.bottom > 0;
    // The system Back action can hide the keyboard while leaving focus intact.
    if (_keyboardWasVisible && !keyboardIsVisible && _searchFocus.hasFocus) {
      _searchFocus.unfocus();
    }
    _keyboardWasVisible = keyboardIsVisible;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _searchFocus.dispose();
    super.dispose();
  }

  Future<void> _refresh() => Future.wait([
    ref.read(draftsProvider.notifier).refresh(),
    ref.read(completedCVSyncProvider).refresh(),
    ref.read(applicationLibraryProvider.notifier).refresh(),
    ref.read(coverLettersProvider.notifier).refresh(),
  ]);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final workspace = ref.watch(workspaceProvider);
    final folders = workspace.folders;
    final draftsState = ref.watch(draftsProvider);
    final pdfState = ref.watch(completedCVProvider);
    final appState = ref.watch(applicationLibraryProvider);
    final isLoading =
        folders.isEmpty &&
        (draftsState.isLoading || pdfState.isLoading || appState.isLoading);
    final hasError =
        draftsState.hasError || pdfState.hasError || appState.hasError;
    final result = folders
        .where(
          (folder) => '${folder.title} ${folder.company ?? ''}'
              .toLowerCase()
              .contains(_query),
        )
        .toList();
    return CleverPageScaffold(
      title: l10n.myCVs,
      headerTrailing: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          NotificationBellButton(),
          SizedBox(width: 8),
          ProfileAvatar(),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final textScale = MediaQuery.textScalerOf(context);
          final columns =
              constraints.maxWidth >= 352 && textScale.scale(16) <= 20 ? 2 : 1;
          final tileHeight =
              166.0 + (textScale.scale(105) - 105).clamp(0.0, double.infinity);
          final archiveHeight =
              112.0 + (textScale.scale(50) - 50).clamp(0.0, double.infinity);
          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.paddingOf(context).bottom,
            ),
            child: CleverScrollFade(
              scrollAwareBottomFadeHeight: 40,
              child: RefreshIndicator(
                onRefresh: _refresh,
                child: CustomScrollView(
                  key: const PageStorageKey('draft-folder-grid'),
                  physics: const AlwaysScrollableScrollPhysics(),
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(24, 24, 24, 12),
                      sliver: SliverToBoxAdapter(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            TextField(
                              focusNode: _searchFocus,
                              textInputAction: TextInputAction.search,
                              onTapOutside: (_) => _searchFocus.unfocus(),
                              onChanged: (value) => setState(
                                () => _query = value.trim().toLowerCase(),
                              ),
                              decoration: InputDecoration(
                                hintText: l10n.workspaceSearch,
                                prefixIcon: const Icon(Icons.search_rounded),
                                filled: true,
                                fillColor: CleverColors.surfaceRaised,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(20),
                                  borderSide: const BorderSide(
                                    color: CleverColors.borderSubtle,
                                  ),
                                ),
                              ),
                            ),
                            if (workspace.archive.isNotEmpty) ...[
                              const SizedBox(height: 20),
                              SizedBox(
                                height: archiveHeight,
                                child: DraftFolderPocket(
                                  pdfs: workspace.archive,
                                  color: CleverColors.surfaceRaised,
                                  archive: true,
                                  onTap: () =>
                                      context.push(AppRoutes.draftArchive),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          l10n.workspaceArchive,
                                          style: CleverTypography.bodyStrong,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      DecoratedBox(
                                        decoration: BoxDecoration(
                                          color: CleverColors.surfaceField,
                                          borderRadius: BorderRadius.circular(
                                            99,
                                          ),
                                        ),
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 4,
                                          ),
                                          child: Text(
                                            '${workspace.archive.length} PDF',
                                            style: CleverTypography.label,
                                            textAlign: TextAlign.center,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      const Icon(Icons.chevron_right, size: 20),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                            const SizedBox(height: 20),
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    l10n.workspaceTitle,
                                    style: CleverTypography.h4,
                                  ),
                                ),
                                if (result.isNotEmpty) ...[
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: Text(
                                      l10n.workspaceFolderCount(result.length),
                                      textAlign: TextAlign.end,
                                      style: CleverTypography.caption.copyWith(
                                        color: CleverColors.textSecondary,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            if (isLoading)
                              const Center(child: CircularProgressIndicator()),
                            if (hasError)
                              TextButton(
                                onPressed: _refresh,
                                child: Text(l10n.workspaceStatusUnavailable),
                              ),
                          ],
                        ),
                      ),
                    ),
                    if (result.isEmpty && !isLoading && !hasError)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: DraftsEmptyState(
                          title: folders.isEmpty
                              ? l10n.workspaceEmptyTitle
                              : l10n.workspaceNoMatch,
                          subtitle: folders.isEmpty
                              ? l10n.workspaceEmptySubtitle
                              : l10n.workspaceNoMatchHint,
                        ),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
                        sliver: SliverGrid.builder(
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: columns,
                                mainAxisExtent: tileHeight,
                                mainAxisSpacing: 12,
                                crossAxisSpacing: 12,
                              ),
                          itemCount: result.length,
                          itemBuilder: (context, index) =>
                              _folderTile(context, result[index]),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _folderTile(BuildContext context, WorkspaceFolder folder) {
    final l10n = AppLocalizations.of(context)!;
    final title = folder.title.isEmpty ? l10n.untitled : folder.title;
    return DraftFolderHero(
      key: ValueKey(folder.key),
      folderKey: folder.key,
      title: title,
      pdfs: folder.pdfs,
      child: DraftFolderPocket(
        pdfs: folder.pdfs,
        color: DraftFolderPocket.colorFor(folder.key),
        onTap: () => context.push(
          AppRoutes.folderFor(folder.key),
          extra: CleverTransitionKind.folder,
        ),
        onLongPress: folder.hasActions
            ? () => _folderMenu(context, ref, folder)
            : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            if (folder.applications.isNotEmpty) ...[
              _StatusSummary(folder.applications, compact: true),
              const SizedBox(height: 4),
            ],
            Text(
              title,
              style: CleverTypography.bodyStrong,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              [
                if (folder.company?.trim().isNotEmpty == true) folder.company!,
                '${folder.pdfs.length} PDF',
                if (folder.coverLetters.isNotEmpty)
                  l10n.coverLetterCountChip(folder.coverLetters.length),
              ].join(' · '),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: CleverTypography.caption.copyWith(
                color: CleverColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DraftArchivePage extends ConsumerWidget {
  const DraftArchivePage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final pdfs = ref.watch(workspaceProvider).archive;
    return CleverPageScaffold(
      title: l10n.workspaceArchive,
      onClose: () =>
          context.canPop() ? context.pop() : context.go(AppRoutes.drafts),
      scrollable: true,
      contentPadding: const EdgeInsets.fromLTRB(24, 24, 24, 12),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.workspaceArchiveHelp),
          const SizedBox(height: 16),
          for (final (index, pdf) in pdfs.indexed) ...[
            if (index > 0) const SizedBox(height: 12),
            WorkspacePdfRow(pdf: pdf),
          ],
        ],
      ),
    );
  }
}

class DraftFolderPage extends ConsumerStatefulWidget {
  const DraftFolderPage({
    super.key,
    this.folderKey,
    this.applicationId,
    this.animateFromGrid = false,
  });
  final String? folderKey;
  final String? applicationId;
  final bool animateFromGrid;

  @override
  ConsumerState<DraftFolderPage> createState() => _DraftFolderPageState();
}

class _DraftFolderPageState extends ConsumerState<DraftFolderPage> {
  bool _opened = false;
  bool _isCheckingExportPrompt = false;
  String? _recordedId;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _refresh);
    WidgetsBinding.instance.addPostFrameCallback((_) => _refresh());
  }

  void _refresh() {
    if (mounted) {
      unawaited(ref.read(applicationLibraryProvider.notifier).refresh());
      unawaited(_checkPendingExportPrompt());
    }
  }

  Future<void> _checkPendingExportPrompt() async {
    if (_isCheckingExportPrompt || !mounted) return;
    if (!(ModalRoute.of(context)?.isCurrent ?? false)) return;
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    if (lifecycle != null && lifecycle != AppLifecycleState.resumed) return;
    if (ref.read(pendingExportPromptProvider) == null) return;
    _isCheckingExportPrompt = true;
    try {
      await consumePendingExportPrompt(
        context,
        ref,
        surface: 'draft_folder',
        presentPaywall: ref.read(paywallPresenterProvider),
      );
    } finally {
      _isCheckingExportPrompt = false;
    }
  }

  @override
  void didUpdateWidget(covariant DraftFolderPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.applicationId != widget.applicationId) _opened = false;
    if (oldWidget.folderKey != widget.folderKey) _recordedId = null;
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _statusFor(
    CompletedCV pdf,
    WorkspaceFolder folder,
    List<JobApplication> linked,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    if (linked.isEmpty) {
      await showRecordApplication(
        context,
        ref,
        pdf,
        folder.applications,
        onRecorded: (id) => setState(() => _recordedId = id),
      );
      return;
    }
    final app = linked.length == 1
        ? linked.single
        : await showWorkspaceSheet<JobApplication>(
            context,
            l10n.workspaceChooseApplication,
            Column(
              children: [
                for (final candidate in linked)
                  ListTile(
                    title: Text(applicationTitle(candidate)),
                    subtitle: Text(
                      '${applicationStatusLabel(l10n, candidate.status)} · ${candidate.submittedOn}',
                    ),
                    onTap: () => Navigator.pop(context, candidate),
                  ),
              ],
            ),
          );
    if (app != null && mounted) await showApplicationStatus(context, ref, app);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isCurrentRoute = ModalRoute.of(context)?.isCurrent ?? false;
    if (isCurrentRoute &&
        ref.read(pendingExportPromptProvider) != null &&
        !_isCheckingExportPrompt) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _checkPendingExportPrompt();
      });
    }
    ref.listen(pendingExportPromptProvider, (_, next) {
      if (next != null && mounted) {
        _checkPendingExportPrompt();
      }
    });
    final apps = ref.watch(applicationLibraryProvider);
    final selected = apps.value?.applications
        .where((app) => app.id == widget.applicationId)
        .firstOrNull;
    final key = widget.folderKey ?? selected?.folderKey;
    final folder = ref
        .watch(workspaceProvider)
        .folders
        .where((folder) => folder.key == key)
        .firstOrNull;
    if (selected != null && !_opened) {
      _opened = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) showApplicationActions(context, ref, selected);
      });
    }
    final draft = folder?.drafts.firstOrNull;
    final recorded = folder?.applications
        .where(
          (app) =>
              app.id == _recordedId &&
              app.status == JobApplicationStatus.pending,
        )
        .firstOrNull;
    return CleverPageScaffold(
      title: l10n.workspaceTitle,
      onClose: () =>
          context.canPop() ? context.pop() : context.go(AppRoutes.drafts),
      headerTrailing: folder != null && folder.hasActions
          ? IconButton(
              onPressed: () => _folderMenu(context, ref, folder),
              icon: const Icon(
                Icons.more_horiz,
                color: CleverColors.textOnDark,
              ),
            )
          : null,
      body: Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
        child: folder == null
            ? (apps.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : Column(
                      children: [
                        Text(l10n.workspaceFolderUnavailable),
                        TextButton(
                          onPressed: () => context.go(AppRoutes.notifications),
                          child: Text(l10n.notifications),
                        ),
                      ],
                    ))
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DraftFolderHero(
                    enabled: widget.animateFromGrid,
                    folderKey: folder.key,
                    title: folder.title.isEmpty ? l10n.untitled : folder.title,
                    pdfs: folder.pdfs,
                    child: _WorkspaceCard(
                      glow: true,
                      onLongPress: folder.hasActions
                          ? () => _folderMenu(context, ref, folder)
                          : null,
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      folder.title.isEmpty
                                          ? l10n.untitled
                                          : folder.title,
                                      style: CleverTypography.h3,
                                    ),
                                    if (folder.company?.trim().isNotEmpty ==
                                        true)
                                      Text(
                                        folder.company!,
                                        style: CleverTypography.body.copyWith(
                                          color: CleverColors.textSecondary,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              if (!apps.isLoading && !apps.hasError)
                                Builder(
                                  builder: (context) {
                                    final pendingApps = folder.applications
                                        .where(
                                          (a) =>
                                              a.status ==
                                              JobApplicationStatus.pending,
                                        )
                                        .toList();
                                    if (pendingApps.isEmpty) {
                                      return const SizedBox.shrink();
                                    }
                                    final hasReminder = pendingApps.any(
                                      (a) => a.reminderAt != null,
                                    );
                                    return Padding(
                                      padding: const EdgeInsets.only(left: 8),
                                      child: IconButton.filledTonal(
                                        onPressed: () {
                                          if (pendingApps.length == 1) {
                                            showApplicationReminder(
                                              context,
                                              ref,
                                              pendingApps.single,
                                            );
                                          } else {
                                            _history(context, ref, folder);
                                          }
                                        },
                                        tooltip: hasReminder
                                            ? l10n.workspaceReminderScheduled
                                            : l10n.workspaceReminderSet,
                                        icon: Icon(
                                          hasReminder
                                              ? Icons
                                                    .notifications_active_rounded
                                              : Icons
                                                    .notifications_active_outlined,
                                          size: 20,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            draft == null
                                ? l10n.workspaceNoDraft
                                : '${l10n.workspaceUpdated} ${formatRelativeTime(draft.createdAt, l10n)}',
                            style: CleverTypography.label.copyWith(
                              color: CleverColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                flex: 2,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${folder.pdfs.length}',
                                      style: CleverTypography.display,
                                    ),
                                    Text(
                                      l10n.workspacePdfTotal,
                                      style: CleverTypography.label,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(
                                height: 60,
                                child: VerticalDivider(
                                  width: 24,
                                  color: CleverColors.borderSubtle,
                                ),
                              ),
                              Expanded(
                                flex: 3,
                                child: apps.hasError || apps.isLoading
                                    ? TextButton(
                                        onPressed: _refresh,
                                        child: Text(
                                          l10n.workspaceStatusUnavailable,
                                        ),
                                      )
                                    : folder.applications.isEmpty
                                    ? Text(
                                        l10n.workspaceNoApplication,
                                        style: CleverTypography.caption,
                                      )
                                    : InkWell(
                                        onTap: () =>
                                            _history(context, ref, folder),
                                        child: _StatusSummary(
                                          folder.applications,
                                        ),
                                      ),
                              ),
                            ],
                          ),
                          if (draft != null) ...[
                            const SizedBox(height: 12),
                            LayoutBuilder(
                              builder: (context, dimensions) {
                                const buttonPadding = 12.0;
                                const gap = 8.0;
                                final labelWidth =
                                    (dimensions.maxWidth - gap) / 2 -
                                    2 * buttonPadding;
                                final stack =
                                    [
                                      l10n.workspaceReview,
                                      l10n.workspaceTemplates,
                                    ].any(
                                      (label) =>
                                          TextPainter.computeWidth(
                                            text: TextSpan(
                                              text: label,
                                              style:
                                                  CleverTypography.bodyStrong,
                                            ),
                                            textDirection: Directionality.of(
                                              context,
                                            ),
                                            textScaler: MediaQuery.textScalerOf(
                                              context,
                                            ),
                                          ) >
                                          labelWidth,
                                    );
                                final review = CleverButton(
                                  label: l10n.workspaceReview,
                                  height: 50,
                                  labelStyle: CleverTypography.bodyStrong,
                                  horizontalPadding: buttonPadding,
                                  onTap: () => _openDraft(
                                    context,
                                    ref,
                                    draft,
                                    folder.key,
                                  ),
                                );
                                final choose = CleverButton(
                                  label: l10n.workspaceTemplates,
                                  height: 50,
                                  labelStyle: CleverTypography.bodyStrong,
                                  horizontalPadding: buttonPadding,
                                  style: CleverButtonStyle.canvas,
                                  onTap: () => _openDraft(
                                    context,
                                    ref,
                                    draft,
                                    folder.key,
                                    chooseTemplate: true,
                                  ),
                                );
                                if (stack) {
                                  return Column(
                                    children: [
                                      review,
                                      const SizedBox(height: gap),
                                      choose,
                                    ],
                                  );
                                }
                                return Row(
                                  children: [
                                    Expanded(child: review),
                                    const SizedBox(width: gap),
                                    Expanded(child: choose),
                                  ],
                                );
                              },
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  if (recorded != null) ...[
                    const SizedBox(height: 16),
                    _WorkspaceCard(
                      fill: CleverColors.surfaceSelected,
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        16,
                        4,
                        8,
                        4,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              l10n.workspaceApplicationSaved,
                              style: CleverTypography.label,
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton.filledTonal(
                            onPressed: () =>
                                showApplicationReminder(context, ref, recorded),
                            tooltip: recorded.reminderAt == null
                                ? l10n.workspaceReminderSet
                                : l10n.workspaceReminderScheduled,
                            icon: Icon(
                              recorded.reminderAt == null
                                  ? Icons.notifications_active_outlined
                                  : Icons.notifications_active_rounded,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  Expanded(
                    child: ListView(
                      key: PageStorageKey(('draft-folder-body', folder.key)),
                      padding: EdgeInsets.only(
                        bottom: 16 + MediaQuery.paddingOf(context).bottom,
                      ),
                      children: [
                        Text(l10n.workspacePdfHeading, style: CleverTypography.h4),
                        const SizedBox(height: 12),
                        if (folder.pdfs.isEmpty)
                          _WorkspaceCard(
                            fill: CleverColors.surfaceSelected,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 24,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                const Icon(Icons.description_outlined),
                                const SizedBox(height: 8),
                                Text(
                                  l10n.workspaceNoPdf,
                                  style: CleverTypography.h4,
                                  textAlign: TextAlign.center,
                                ),
                                if (draft != null)
                                  Text(
                                    l10n.workspaceNoPdfHelp,
                                    textAlign: TextAlign.center,
                                  ),
                                if (folder.applications.isNotEmpty)
                                  TextButton(
                                    onPressed: () =>
                                        _history(context, ref, folder),
                                    child: Text(l10n.workspaceHistory),
                                  ),
                              ],
                            ),
                          )
                        else
                          for (final (index, pdf) in folder.pdfs.indexed) ...[
                            if (index > 0) const SizedBox(height: 12),
                            WorkspacePdfRow(
                              pdf: pdf,
                              applications: apps.hasError || apps.isLoading
                                  ? null
                                  : apps.value?.forPdf(pdf.id),
                              onStatus: () => _statusFor(
                                pdf,
                                folder,
                                apps.value?.forPdf(pdf.id) ?? [],
                              ),
                              onRecordAnother: apps.hasError || apps.isLoading
                                  ? null
                                  : () => showRecordApplication(
                                      context,
                                      ref,
                                      pdf,
                                      folder.applications,
                                      forceNew: true,
                                      onRecorded: (id) =>
                                          setState(() => _recordedId = id),
                                    ),
                            ),
                          ],
                        const SizedBox(height: 22),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                l10n.coverLetterFolderSectionTitle,
                                style: CleverTypography.h4,
                              ),
                            ),
                            TextButton(
                              onPressed: () => context.push(
                                AppRoutes.coverLetterSetup,
                                extra: CoverLetterSetupArgs(
                                  folderKey: folder.key,
                                ),
                              ),
                              child: Text(
                                '+ ${l10n.coverLetterFolderAddCta}',
                                style: CleverTypography.label.copyWith(
                                  color: CleverColors.textLink,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        if (folder.coverLetters.isEmpty)
                          _WorkspaceCard(
                            fill: CleverColors.surfaceSelected,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    l10n.coverLetterFolderEmpty,
                                    style: CleverTypography.caption.copyWith(
                                      color: CleverColors.textSecondary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )
                        else
                          for (final (idx, letter)
                              in folder.coverLetters.indexed) ...[
                            if (idx > 0) const SizedBox(height: 10),
                            _WorkspaceCard(
                              padding: const EdgeInsets.all(14),
                              child: InkWell(
                                onTap: () => context.push(
                                  AppRoutes.coverLetterEditor,
                                  extra: letter,
                                ),
                                onLongPress: () =>
                                    showCoverLetterActions(context, ref, letter),
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: CleverColors.surfaceField,
                                        borderRadius: BorderRadius.circular(99),
                                      ),
                                      child: Text(
                                        l10n.coverLetterBadge,
                                        style: CleverTypography.micro.copyWith(
                                          color: CleverColors.textAccent,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            letter.subject,
                                            style: CleverTypography.bodyStrong,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          Text(
                                            [
                                              formatRelativeTime(
                                                letter.updatedAt,
                                                l10n,
                                              ),
                                              l10n.coverLetterWordsCount(
                                                letter.wordCount,
                                              ),
                                              if (letter.hasExportedPdf) 'PDF',
                                            ].join(' · '),
                                            style: CleverTypography.caption
                                                .copyWith(
                                                  color: CleverColors
                                                      .textSecondary,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const Icon(
                                      Icons.chevron_right_rounded,
                                      size: 20,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

void _openDraft(
  BuildContext context,
  WidgetRef ref,
  CVData draft,
  String folderKey, {
  bool chooseTemplate = false,
}) {
  ref.read(cvCreationProvider.notifier)
    ..startNewCV(
      JobInput(
        jobTitle: draft.jobTitle,
        company: draft.company,
        jobDescription: draft.jobDescription,
      ),
    )
    ..setUserProfile(draft.userProfile)
    ..setSummary(draft.summary)
    ..setAnalysis(draft.analysis)
    ..setStyle(draft.styleId)
    ..setContentLocale(draft.contentLocale)
    ..setCurrentDraftId(draft.id)
    ..setExportReturnPath(AppRoutes.folderFor(folderKey));
  if (chooseTemplate) {
    context.push(AppRoutes.createStyleSelection);
  } else {
    context.push(
      AppRoutes.createUserData,
      extra: TailoredCVResult(
        profile: draft.userProfile,
        summary: draft.summary,
        analysis: draft.analysis,
        fromDraft: true,
      ),
    );
  }
}

Future<void> _folderMenu(
  BuildContext context,
  WidgetRef ref,
  WorkspaceFolder folder,
) async {
  final l10n = AppLocalizations.of(context)!;
  final choice = await showWorkspaceSheet<String>(
    context,
    folder.title,
    Column(
      children: [
        if (folder.applications.isNotEmpty)
          ListTile(
            leading: const Icon(Icons.history),
            title: Text(l10n.workspaceHistory),
            onTap: () => Navigator.pop(context, 'history'),
          ),
        if (folder.drafts.length > 1)
          ListTile(
            leading: const Icon(Icons.description_outlined),
            title: Text(l10n.workspaceVersions),
            onTap: () => Navigator.pop(context, 'versions'),
          ),
        if (folder.drafts.isNotEmpty)
          ListTile(
            leading: const Icon(Icons.delete_outline),
            title: Text(l10n.workspaceDeleteData),
            onTap: () => Navigator.pop(context, 'delete'),
          ),
      ],
    ),
  );
  if (!context.mounted) return;
  if (choice == 'history') return _history(context, ref, folder);
  if (choice == 'versions') {
    final selected = await showWorkspaceSheet<CVData>(
      context,
      l10n.workspaceVersions,
      Column(
        children: [
          for (final draft in folder.drafts)
            ListTile(
              title: Text(formatRelativeTime(draft.createdAt, l10n)),
              subtitle: Text(draft.contentLocale ?? ''),
              onTap: () => Navigator.pop(context, draft),
            ),
        ],
      ),
    );
    if (selected != null && context.mounted)
      _openDraft(context, ref, selected, folder.key);
    return;
  }
  if (choice == 'delete') {
    final confirmed = await CleverConfirmSheet.show(
      context,
      title: l10n.workspaceDeleteData,
      message: l10n.workspaceDeleteDataHelp,
      confirmLabel: l10n.delete,
    );
    if (confirmed == true && context.mounted) {
      await runWorkspaceMutation(context, () async {
        final ids = folder.drafts.map((draft) => draft.id).toList();
        await ref.read(draftSyncProvider).deleteFolderNow(ids);
        await ref.read(draftsProvider.notifier).deleteDraftsByIds(ids);
      });
    }
  }
}

Future<void> _history(
  BuildContext context,
  WidgetRef ref,
  WorkspaceFolder folder,
) async {
  final l10n = AppLocalizations.of(context)!;
  final app = await showWorkspaceSheet<JobApplication>(
    context,
    l10n.workspaceHistory,
    Column(
      children: [
        for (final app in folder.applications)
          ListTile(
            leading: Icon(
              applicationStatusIcon(app.status),
              color: applicationStatusColor(app.status),
            ),
            title: Text(applicationTitle(app)),
            subtitle: Text(
              '${applicationStatusLabel(l10n, app.status)} · ${app.submittedOn}${app.reminderAt == null ? '' : '\n${reminderLabel(context, app.reminderAt!)}'}',
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.pop(context, app),
          ),
      ],
    ),
  );
  if (app != null && context.mounted)
    await showApplicationActions(context, ref, app);
}

class _StatusSummary extends StatelessWidget {
  const _StatusSummary(this.applications, {this.compact = false});
  final List<JobApplication> applications;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final rows = <Widget>[];
    for (final status in JobApplicationStatus.values) {
      final count = applications.where((app) => app.status == status).length;
      if (compact && count == 0) continue;
      final color = applicationStatusColor(status);
      final label = applicationStatusLabel(l10n, status);
      final style =
          (compact ? CleverTypography.micro : CleverTypography.caption)
              .copyWith(color: color);
      rows.add(
        Row(
          mainAxisSize: compact ? MainAxisSize.min : MainAxisSize.max,
          children: [
            Icon(applicationStatusIcon(status), size: 12, color: color),
            const SizedBox(width: 4),
            if (compact)
              Semantics(
                label: '$label: $count',
                excludeSemantics: true,
                child: Text('$count', style: style),
              )
            else ...[
              Expanded(child: Text(label, style: style)),
              Text('$count', style: CleverTypography.caption),
            ],
          ],
        ),
      );
    }
    return compact
        ? FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Row(
              spacing: 8,
              mainAxisSize: MainAxisSize.min,
              children: rows,
            ),
          )
        : Column(children: rows);
  }
}

class _WorkspaceCard extends StatelessWidget {
  const _WorkspaceCard({
    required this.child,
    this.fill = CleverColors.surfaceRaised,
    this.onLongPress,
    this.glow = false,
    this.padding = const EdgeInsets.all(12),
  });
  final Widget child;
  final Color fill;
  final bool glow;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) => Material(
    color: fill,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(24),
      side: BorderSide(
        color: CleverColors.borderSubtle.withValues(alpha: glow ? 1 : .45),
      ),
    ),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onLongPress: onLongPress,
      child: Stack(
        children: [
          if (glow) ...[
            const Positioned(
              top: -52,
              right: -38,
              width: 220,
              height: 150,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    colors: [Color(0x664F8BFF), Color(0x006FA3FF)],
                  ),
                ),
              ),
            ),
            const Positioned(
              top: 15,
              right: -127,
              width: 200,
              height: 120,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    colors: [Color(0x80FFB600), Color(0x00F7CF6B)],
                  ),
                ),
              ),
            ),
          ],
          Padding(padding: padding, child: child),
        ],
      ),
    ),
  );
}
