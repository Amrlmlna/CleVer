import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:clever/l10n/generated/app_localizations.dart';
import '../../../core/theme/clever/clever_colors.dart';
import '../../../domain/entities/cv_data.dart';
import '../../../domain/entities/job_input.dart';
import '../../../domain/entities/tailored_cv_result.dart';
import '../../common/widgets/clever/clever_form_toggle.dart';
import '../../common/widgets/clever_page_header.dart';
import '../../common/widgets/notification_bell_button.dart';
import '../../common/widgets/profile_avatar.dart';
import '../../cv/providers/cv_generation_provider.dart';
import '../providers/draft_provider.dart';
import '../providers/draft_sync_provider.dart';
import '../../../core/services/analytics_service.dart';
import '../widgets/drafts_content.dart';
import '../widgets/completed_cvs_grid.dart';

class DraftsPage extends ConsumerStatefulWidget {
  const DraftsPage({super.key});

  @override
  ConsumerState<DraftsPage> createState() => _DraftsPageState();
}

class _DraftsPageState extends ConsumerState<DraftsPage>
    with SingleTickerProviderStateMixin {
  String _searchQuery = '';
  String? _selectedFolder;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    final pendingTab = ref.read(draftsPendingTabProvider);
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: pendingTab?.clamp(0, 1) ?? 0,
    );
    if (pendingTab != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          ref.read(draftsPendingTabProvider.notifier).state = null;
        }
      });
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _handleDraftSelection(CVData draft) {
    final notifier = ref.read(cvCreationProvider.notifier);

    notifier.setJobInput(
      JobInput(
        jobTitle: draft.jobTitle,
        company: draft.company,
        jobDescription: draft.jobDescription,
      ),
    );

    notifier.setUserProfile(draft.userProfile);

    notifier.setSummary(draft.summary);

    notifier.setAnalysis(draft.analysis);

    notifier.setStyle(draft.styleId);

    notifier.setContentLocale(draft.contentLocale);

    notifier.setCurrentDraftId(draft.id);

    final tailoredResult = TailoredCVResult(
      profile: draft.userProfile,
      summary: draft.summary,
      analysis: draft.analysis,
      // Resume never auto-opens the analysis sheet; the card covers it.
      fromDraft: true,
    );
    context.push('/create/user-data', extra: tailoredResult);
  }

  void _handleDelete(String id, int currentFolderCount) {
    // 1. Analytics
    AnalyticsService().trackDraftDeleted(id);

    // 2. Immediate Cloud Sync
    ref.read(draftSyncProvider).deleteDraftNow(id);

    // 3. Local Delete
    ref.read(draftsProvider.notifier).deleteDraft(id);

    if (currentFolderCount <= 1 && _selectedFolder != null) {
      setState(() {
        _selectedFolder = null;
      });
    }
  }

  void _handleFolderDelete(String title, List<String> ids) {
    // 1. Analytics
    AnalyticsService().trackFolderDeleted(title, ids.length);

    // 2. Immediate Cloud Sync
    ref.read(draftSyncProvider).deleteFolderNow(ids);

    // 3. Local Delete by explicit folder draft IDs (handles untitled folders)
    ref.read(draftsProvider.notifier).deleteDraftsByIds(ids);

    if (_selectedFolder == title) {
      setState(() {
        _selectedFolder = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final draftsAsync = ref.watch(draftsProvider);

    ref.listen<int?>(draftsPendingTabProvider, (_, next) {
      if (next != null) {
        setState(() => _selectedFolder = null);
        _tabController.animateTo(next.clamp(0, 1));
        ref.read(draftsPendingTabProvider.notifier).state = null;
      }
    });

    return Scaffold(
      backgroundColor: CleverColors.bgCanvas,
      body: Column(
        children: [
          // --- HEADER BAND (shared Clever design) ---
          CleverPageHeader(
            // Folder mode: back arrow clears the selection instead of popping.
            title: _selectedFolder ?? AppLocalizations.of(context)!.myCVs,
            onClose: _selectedFolder != null
                ? () => setState(() => _selectedFolder = null)
                : null,
            trailing: const Row(
              children: [
                NotificationBellButton(),
                SizedBox(width: 8),
                ProfileAvatar(),
              ],
            ),
          ),

          // --- TAB BAR SECTION ---
          if (_selectedFolder == null) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 12),
              // The pill follows the controller so a swipe between the tabs
              // keeps the toggle in sync.
              child: AnimatedBuilder(
                animation: _tabController,
                builder: (context, _) {
                  return CleverFormToggle(
                    segments: [
                      CleverToggleSegment(
                        label: AppLocalizations.of(context)!.drafts,
                      ),
                      CleverToggleSegment(
                        label: AppLocalizations.of(context)!.generated,
                      ),
                    ],
                    activeIndex: _tabController.index,
                    onChanged: (index) => _tabController.animateTo(index),
                  );
                },
              ),
            ),
          ] else
            const SizedBox(height: 16),

          Expanded(
            child: TabBarView(
              controller: _tabController,
              physics: _selectedFolder != null
                  ? const NeverScrollableScrollPhysics()
                  : null,
              children: [
                _buildDraftsTab(draftsAsync),
                const CompletedCVsGrid(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDraftsTab(AsyncValue<List<CVData>> draftsAsync) {
    return draftsAsync.when(
      loading: () => DraftsContent(
        folders: const {},
        currentDrafts: const [],
        selectedFolderName: _selectedFolder,
        searchQuery: _searchQuery,
        isLoading: true,
        onSearchChanged: (val) => setState(() => _searchQuery = val),
        onFolderSelected: (val) => setState(() => _selectedFolder = val),
        onDraftSelected: _handleDraftSelection,
        onDraftDeleted: (id) => _handleDelete(id, 0),
        onFolderDeleted: _handleFolderDelete,
      ),
      error: (err, stack) => DraftsContent(
        folders: const {},
        currentDrafts: const [],
        selectedFolderName: _selectedFolder,
        searchQuery: _searchQuery,
        isLoading: false,
        errorMessage: err.toString(),
        onSearchChanged: (val) => setState(() => _searchQuery = val),
        onFolderSelected: (val) => setState(() => _selectedFolder = val),
        onDraftSelected: _handleDraftSelection,
        onDraftDeleted: (id) => _handleDelete(id, 0),
        onFolderDeleted: _handleFolderDelete,
      ),
      data: (drafts) {
        final totalFolderCount = drafts
            .map((d) => d.jobTitle.isNotEmpty ? d.jobTitle : 'Tanpa Judul')
            .toSet()
            .length;
        final normalizedQuery = _searchQuery.trim().toLowerCase();
        final filteredDrafts = normalizedQuery.isEmpty
            ? drafts
            : drafts
                  .where(
                    (d) => d.jobTitle.toLowerCase().contains(normalizedQuery),
                  )
                  .toList();
        final Map<String, List<CVData>> folders = {};
        for (var draft in filteredDrafts) {
          final key = draft.jobTitle.isNotEmpty
              ? draft.jobTitle
              : 'Tanpa Judul';
          if (!folders.containsKey(key)) {
            folders[key] = [];
          }
          folders[key]!.add(draft);
        }

        List<CVData> currentDrafts = [];
        if (_selectedFolder != null) {
          currentDrafts = folders[_selectedFolder] ?? [];
        }

        return DraftsContent(
          folders: folders,
          currentDrafts: currentDrafts,
          selectedFolderName: _selectedFolder,
          searchQuery: _searchQuery,
          totalFolderCount: totalFolderCount,
          isLoading: false,
          onSearchChanged: (val) => setState(() => _searchQuery = val),
          onFolderSelected: (val) => setState(() => _selectedFolder = val),
          onDraftSelected: _handleDraftSelection,
          onDraftDeleted: (id) => _handleDelete(id, currentDrafts.length),
          onFolderDeleted: _handleFolderDelete,
        );
      },
    );
  }
}
