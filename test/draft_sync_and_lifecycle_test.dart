import 'dart:convert';

import 'package:clever/data/datasources/local_draft_datasource.dart';
import 'package:clever/data/datasources/remote_library_datasource.dart';
import 'package:clever/data/repositories/api_draft_repository.dart';
import 'package:clever/domain/entities/app_user.dart';
import 'package:clever/domain/entities/cv_data.dart';
import 'package:clever/domain/entities/job_input.dart';
import 'package:clever/domain/entities/tailor_analysis.dart';
import 'package:clever/domain/entities/user_profile.dart';
import 'package:clever/presentation/auth/providers/auth_state_provider.dart';
import 'package:clever/presentation/cv/providers/cv_generation_provider.dart';
import 'package:clever/presentation/drafts/providers/draft_provider.dart';
import 'package:clever/presentation/drafts/providers/draft_sync_provider.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _CountingDraftStorage extends LocalDraftDataSource {
  int writes = 0;

  @override
  Future<void> saveDrafts(List<dynamic> drafts) {
    writes++;
    return super.saveDrafts(drafts);
  }
}

class _FakeApiDraftRepository extends ApiDraftRepository {
  final Map<String, CVData> store = {};
  final List<CVData> savedCalls = [];
  bool throwOnSave = false;

  _FakeApiDraftRepository({List<CVData> initial = const []}) {
    for (final d in initial) {
      store[d.id] = d;
    }
  }

  @override
  Future<void> saveDraft(String uid, CVData draft) async {
    savedCalls.add(draft);
    if (throwOnSave) {
      throw Exception('offline');
    }
    store[draft.id] = draft;
  }

  @override
  Future<void> deleteDraft(String uid, String draftId) async {
    store.remove(draftId);
  }

  @override
  Future<List<CVData>> getDrafts(String uid) async {
    return store.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }
}

CVData _sampleDraft(
  String id, {
  String jobTitle = 'Software Engineer',
  String? company = 'Acme',
  String jobDescription = 'Build Dart apps',
  String? contentLocale = 'en',
  TailorAnalysis? analysis,
  DateTime? createdAt,
}) {
  return CVData(
    id: id,
    userProfile: const UserProfile(fullName: 'Budi', email: 'budi@test.com'),
    summary: 'Summary for $id',
    styleId: 'ats',
    createdAt: createdAt ?? DateTime(2026, 12, 1, 10),
    jobTitle: jobTitle,
    company: company,
    jobDescription: jobDescription,
    contentLocale: contentLocale,
    analysis: analysis,
  );
}

ProviderContainer _makeContainer({
  required _FakeApiDraftRepository fakeApi,
  AppUser? user = const AppUser(uid: 'u1', email: 'budi@test.com'),
}) {
  return ProviderContainer(
    overrides: [
      apiDraftRepositoryProvider.overrideWithValue(fakeApi),
      authStateProvider.overrideWith((ref) => Stream.value(user)),
    ],
  );
}

void main() {
  setUpAll(() async {
    await dotenv.load(fileName: '.env');
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test(
    'saveFromState syncs immediately without waiting for heartbeat and tolerates API errors',
    () async {
      final fakeApi = _FakeApiDraftRepository();
      final container = _makeContainer(fakeApi: fakeApi);
      addTearDown(container.dispose);

      // Resolve authStream & initial draftsProvider load.
      await container.read(authStateProvider.future);
      await container.read(draftsProvider.future);

      const analysis = TailorAnalysis(naturalResponse: 'Strong match');
      final notifier = container.read(cvCreationProvider.notifier);
      notifier.startNewCV(
        const JobInput(
          jobTitle: 'Backend Engineer',
          company: 'Clever Corp',
          jobDescription: 'Node & TypeScript',
        ),
      );
      notifier.setUserProfile(
        const UserProfile(fullName: 'Budi', email: 'budi@test.com'),
      );
      notifier.setSummary('Backend summary');
      notifier.setContentLocale('id');
      notifier.setAnalysis(analysis);

      await container
          .read(draftsProvider.notifier)
          .saveFromState(container.read(cvCreationProvider));
      // Allow unawaited syncDraftNow microtask to complete.
      await Future<void>.delayed(Duration.zero);

      expect(fakeApi.savedCalls, hasLength(1));
      final synced = fakeApi.savedCalls.single;
      expect(synced.jobTitle, 'Backend Engineer');
      expect(synced.company, 'Clever Corp');
      expect(synced.jobDescription, 'Node & TypeScript');
      expect(synced.contentLocale, 'id');
      expect(synced.analysis, analysis);

      // Local save still succeeds when cloud save fails.
      fakeApi.throwOnSave = true;
      await container
          .read(draftsProvider.notifier)
          .saveDraft(_sampleDraft('d-offline'));
      await Future<void>.delayed(Duration.zero);

      final localDrafts = container.read(draftsProvider).value!;
      expect(localDrafts.map((d) => d.id), containsAll([synced.id, 'd-offline']));
    },
  );

  test(
    'initialCloudFetch uploads local-only drafts and avoids redundant PUTs when local is empty',
    () async {
      final cloudDraft = _sampleDraft(
        'cloud-1',
        createdAt: DateTime(2026, 12, 2, 10),
      );

      // 1. Empty local storage: should NOT re-PUT cloudDraft.
      final apiClean = _FakeApiDraftRepository(initial: [cloudDraft]);
      final cleanContainer = _makeContainer(fakeApi: apiClean);
      addTearDown(cleanContainer.dispose);
      await cleanContainer.read(authStateProvider.future);
      await cleanContainer.read(draftsProvider.future);

      await cleanContainer.read(draftSyncProvider).initialCloudFetch('u1');
      expect(apiClean.savedCalls, isEmpty);
      expect(
        cleanContainer.read(draftsProvider).value!.map((d) => d.id),
        ['cloud-1'],
      );

      // 2. Local-only draft present: should upload it during initialCloudFetch.
      final localDraft = _sampleDraft(
        'local-1',
        createdAt: DateTime(2026, 12, 1, 10),
      );
      SharedPreferences.setMockInitialValues({
        'cv_drafts': jsonEncode([localDraft.toJson()]),
      });
      final apiWithLocal = _FakeApiDraftRepository(initial: [cloudDraft]);
      final dirtyContainer = _makeContainer(fakeApi: apiWithLocal);
      addTearDown(dirtyContainer.dispose);
      await dirtyContainer.read(authStateProvider.future);
      await dirtyContainer.read(draftsProvider.future);

      await dirtyContainer.read(draftSyncProvider).initialCloudFetch('u1');
      expect(apiWithLocal.store.keys, containsAll(['cloud-1', 'local-1']));
      expect(apiWithLocal.savedCalls, [localDraft]);
    },
  );

  test(
    'retry uploads only the edited draft, even with a tied timestamp',
    () async {
      final edited = _sampleDraft(
        'edited',
      ).copyWith(analysis: const TailorAnalysis(naturalResponse: 'Updated'));
      final api = _FakeApiDraftRepository(
        initial: [
          _sampleDraft('edited'),
          _sampleDraft('newer-cloud', createdAt: DateTime(2026, 12, 3)),
          ...List.generate(100, (i) => _sampleDraft('unchanged-$i')),
        ],
      )..throwOnSave = true;
      SharedPreferences.setMockInitialValues({
        'cv_drafts': jsonEncode([edited, _sampleDraft('newer-cloud')]),
      });
      final container = _makeContainer(fakeApi: api);
      addTearDown(container.dispose);
      await container.read(authStateProvider.future);
      await container.read(draftsProvider.future);
      final sync = container.read(draftSyncProvider);

      expect(await sync.initialCloudFetch('u1'), isFalse);
      expect(api.savedCalls, [edited]);
      api.throwOnSave = false;
      expect(await sync.initialCloudFetch('u1'), isTrue);
      expect(api.savedCalls, [edited, edited]);
      expect(api.store['edited'], edited);
      expect(
        container.read(draftsProvider).value!.first,
        api.store['newer-cloud'],
      );
    },
  );

  test('folder deletion persists the remaining drafts once in order', () async {
    final storage = _CountingDraftStorage();
    final drafts = List.generate(100, (i) => _sampleDraft('d-$i'));
    SharedPreferences.setMockInitialValues({'cv_drafts': jsonEncode(drafts)});
    final container = ProviderContainer(
      overrides: [localDraftDataSourceProvider.overrideWithValue(storage)],
    );
    addTearDown(container.dispose);
    await container.read(draftsProvider.future);
    final notifier = container.read(draftsProvider.notifier);
    await notifier.deleteDraftsByIds([]);
    expect(storage.writes, 0);
    await notifier.deleteDraftsByIds([
      ...drafts.take(50).map((d) => d.id),
      'd-0',
      'missing',
    ]);
    expect(storage.writes, 1);
    expect(container.read(draftsProvider).value, drafts.skip(50).toList());
    expect(
      await container.read(draftRepositoryProvider).getDrafts(),
      drafts.skip(50).toList(),
    );
  });

  test(
    'startNewCV clears currentDraftId/analysis and setAnalysis(null) clears analysis',
    () async {
      final fakeApi = _FakeApiDraftRepository();
      final container = _makeContainer(fakeApi: fakeApi);
      addTearDown(container.dispose);
      await container.read(authStateProvider.future);
      await container.read(draftsProvider.future);

      final creation = container.read(cvCreationProvider.notifier);
      creation.startNewCV(
        const JobInput(jobTitle: 'Software Engineer', jobDescription: 'First'),
      );
      creation.setUserProfile(
        const UserProfile(fullName: 'Budi', email: 'budi@test.com'),
      );
      creation.setSummary('First summary');
      creation.setAnalysis(const TailorAnalysis(naturalResponse: 'Fit 90%'));

      await container
          .read(draftsProvider.notifier)
          .saveFromState(container.read(cvCreationProvider));
      final firstId = container.read(cvCreationProvider).currentDraftId;
      expect(firstId, isNotNull);

      // Start CV #2: must get a brand new draft id instead of overwriting #1.
      creation.startNewCV(
        const JobInput(jobTitle: 'Backend Engineer', jobDescription: 'Second'),
      );
      expect(container.read(cvCreationProvider).currentDraftId, isNull);
      expect(container.read(cvCreationProvider).analysis, isNull);

      creation.setUserProfile(
        const UserProfile(fullName: 'Budi', email: 'budi@test.com'),
      );
      creation.setSummary('Second summary');
      await container
          .read(draftsProvider.notifier)
          .saveFromState(container.read(cvCreationProvider));
      final secondId = container.read(cvCreationProvider).currentDraftId;

      expect(secondId, isNotNull);
      expect(secondId, isNot(firstId));
      expect(container.read(draftsProvider).value, hasLength(2));

      // setAnalysis(null) must actually clear analysis.
      creation.setAnalysis(const TailorAnalysis(naturalResponse: 'Temp'));
      expect(container.read(cvCreationProvider).analysis, isNotNull);
      creation.setAnalysis(null);
      expect(container.read(cvCreationProvider).analysis, isNull);
    },
  );

  test(
    'CVData.fromJson & ApiDraftRepository.getDrafts handle nulls, Firestore timestamps, metadata, and malformed docs',
    () async {
      final repo = ApiDraftRepository(
        dataSource: RemoteLibraryDataSource(
          httpClient: MockClient((request) async {
            return http.Response(
              jsonEncode({
                'drafts': [
                  {
                    'id': 'valid-1',
                    'userProfile': {'fullName': 'Budi', 'email': null},
                    'summary': 'Ready',
                    'styleId': null,
                    'createdAt': {'_seconds': 1764576000, '_nanoseconds': 0},
                    'jobTitle': 'Backend Engineer',
                    'company': 'Acme',
                    'jobDescription': 'API work',
                    'contentLocale': 'en',
                  },
                  {
                    'id': 'corrupt-no-profile',
                    'jobTitle': 'Broken Draft',
                  },
                ],
              }),
              200,
            );
          }),
        ),
      );

      final drafts = await repo.getDrafts('u1');
      expect(drafts, hasLength(1));
      final d = drafts.single;
      expect(d.id, 'valid-1');
      expect(d.userProfile.email, '');
      expect(d.styleId, 'ats');
      expect(d.company, 'Acme');
      expect(d.jobDescription, 'API work');
      expect(d.contentLocale, 'en');
      expect(
        d.createdAt,
        DateTime.fromMillisecondsSinceEpoch(1764576000 * 1000),
      );
    },
  );
}
