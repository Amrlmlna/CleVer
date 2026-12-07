import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../domain/entities/cv_data.dart';
import '../../../domain/repositories/draft_repository.dart';
import '../../../data/repositories/draft_repository_impl.dart';
import '../../cv/providers/cv_generation_provider.dart';
import 'package:uuid/uuid.dart';
import '../../../data/datasources/local_draft_datasource.dart';
import 'draft_sync_provider.dart';

final localDraftDataSourceProvider = Provider<LocalDraftDataSource>((ref) {
  return LocalDraftDataSource();
});

final draftRepositoryProvider = Provider<DraftRepository>((ref) {
  final dataSource = ref.watch(localDraftDataSourceProvider);
  return DraftRepositoryImpl(localDataSource: dataSource);
});

final draftsProvider = AsyncNotifierProvider<DraftsNotifier, List<CVData>>(
  DraftsNotifier.new,
);

/// Optional one-shot tab index requested before navigating to DraftsPage
/// (0 = drafts, 1 = generated PDFs). Consumed once by DraftsPage.
final draftsPendingTabProvider = StateProvider<int?>((ref) => null);

class DraftsNotifier extends AsyncNotifier<List<CVData>> {
  late final DraftRepository _repository;

  @override
  Future<List<CVData>> build() async {
    _repository = ref.read(draftRepositoryProvider);
    return _repository.getDrafts();
  }

  Future<void> saveDraft(CVData cv) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await _repository.saveDraft(cv);
      unawaited(ref.read(draftSyncProvider).syncDraftNow(cv));
      return _repository.getDrafts();
    });
  }

  Future<void> saveAllDrafts(List<CVData> drafts) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await _repository.saveAllDrafts(drafts);
      return _repository.getDrafts();
    });
  }

  Future<void> deleteDraft(String id) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await _repository.deleteDraft(id);
      return _repository.getDrafts();
    });
  }

  Future<void> deleteDraftsByJobTitle(String jobTitle) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final drafts = await _repository.getDrafts();
      for (final draft in drafts) {
        if (draft.jobTitle == jobTitle) {
          await _repository.deleteDraft(draft.id);
        }
      }
      return _repository.getDrafts();
    });
  }

  Future<void> deleteDraftsByIds(Iterable<String> ids) async {
    final targetIds = ids.toSet();
    if (targetIds.isEmpty) return;
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      for (final id in targetIds) {
        await _repository.deleteDraft(id);
      }
      return _repository.getDrafts();
    });
  }

  Future<void> saveFromState(CVCreationState creationState) async {
    if (creationState.jobInput == null || creationState.userProfile == null) {
      return;
    }

    final id = creationState.currentDraftId ?? const Uuid().v4();

    if (creationState.currentDraftId == null) {
      ref.read(cvCreationProvider.notifier).setCurrentDraftId(id);
    }

    final cvData = CVData(
      id: id,
      userProfile: creationState.userProfile!,
      summary: creationState.summary ?? '',
      styleId: creationState.selectedStyle,
      createdAt: DateTime.now(),
      jobTitle: creationState.jobInput!.jobTitle,
      company: creationState.jobInput!.company,
      jobDescription: creationState.jobInput!.jobDescription ?? '',
      contentLocale: creationState.contentLocale,
      analysis: creationState.analysis,
    );

    await saveDraft(cvData);
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _repository.getDrafts());
  }

  Future<void> clearAll() async {
    await ref.read(draftRepositoryProvider).saveAllDrafts([]);
    state = const AsyncData([]);
  }
}
