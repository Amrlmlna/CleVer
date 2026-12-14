import 'dart:async';
import 'dart:convert';

import 'package:clever/data/repositories/api_completed_cv_repository.dart';
import 'package:clever/data/repositories/api_draft_repository.dart';
import 'package:clever/data/repositories/api_profile_repository.dart';
import 'package:clever/domain/entities/app_user.dart';
import 'package:clever/domain/entities/completed_cv.dart';
import 'package:clever/domain/entities/cv_data.dart';
import 'package:clever/domain/entities/user_profile.dart';
import 'package:clever/presentation/auth/providers/auth_state_provider.dart';
import 'package:clever/presentation/drafts/providers/completed_cv_provider.dart';
import 'package:clever/presentation/drafts/providers/completed_cv_sync_provider.dart';
import 'package:clever/presentation/drafts/providers/draft_provider.dart';
import 'package:clever/presentation/drafts/providers/draft_sync_provider.dart';
import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:clever/presentation/onboarding/providers/onboarding_provider.dart';
import 'package:clever/presentation/profile/providers/profile_provider.dart';
import 'package:clever/presentation/profile/providers/profile_sync_provider.dart';
import 'package:clever/presentation/profile/widgets/profile_photo_uploader.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _wrapApp(
  Widget child, {
  List<Override> overrides = const [],
}) {
  return ProviderScope(
    overrides: overrides,
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: child),
    ),
  );
}

class _CountingApiProfileRepository extends ApiProfileRepository {
  int getCalls = 0;
  final Completer<UserProfile?> completer = Completer<UserProfile?>();

  @override
  Future<UserProfile?> getProfile(String uid) {
    getCalls++;
    return completer.future;
  }

  @override
  Future<void> saveProfile(String uid, UserProfile profile) async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ProfileController.persistPhotoUrl', () {
    test(
      'persists photoUrl to masterProfileProvider & SharedPreferences even when fullName/email are empty, without dirtying hasChanges',
      () async {
        const initial = UserProfile(fullName: '', email: '');
        SharedPreferences.setMockInitialValues({
          'master_profile_data': jsonEncode(initial.toJson()),
        });

        final container = ProviderContainer(
          overrides: [
            masterProfileProvider.overrideWith(
              (_) => MasterProfileNotifier(initialState: initial),
            ),
          ],
        );
        addTearDown(container.dispose);
        container.listen(profileControllerProvider, (_, __) {});

        final ctrl = container.read(profileControllerProvider.notifier);
        await ctrl.persistPhotoUrl('https://example.com/photo.jpg');

        final state = container.read(profileControllerProvider);
        expect(state.hasChanges, isFalse);
        expect(state.currentProfile.photoUrl, 'https://example.com/photo.jpg');
        expect(state.initialProfile?.photoUrl, 'https://example.com/photo.jpg');
        expect(
          container.read(masterProfileProvider)?.photoUrl,
          'https://example.com/photo.jpg',
        );

        final prefs = await SharedPreferences.getInstance();
        final saved = UserProfile.fromJson(
          jsonDecode(prefs.getString('master_profile_data')!)
              as Map<String, dynamic>,
        );
        expect(saved.photoUrl, 'https://example.com/photo.jpg');

        ctrl.discardChanges();
        expect(
          container.read(profileControllerProvider).currentProfile.photoUrl,
          'https://example.com/photo.jpg',
        );
      },
    );
  });

  group('ProfilePhotoUploader fallback rendering', () {
    testWidgets('renders Icons.person cleanly for null and empty photoUrl', (
      tester,
    ) async {
      await tester.pumpWidget(_wrapApp(const ProfilePhotoUploader(photoUrl: null)));
      await tester.pump();
      expect(find.byIcon(Icons.person), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(_wrapApp(const ProfilePhotoUploader(photoUrl: '')));
      await tester.pump();
      expect(find.byIcon(Icons.person), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('ProfileSyncManager.initialCloudFetch deduplication', () {
    test('deduplicates concurrent initialCloudFetch calls for same uid', () async {
      SharedPreferences.setMockInitialValues({});
      final fakeRepo = _CountingApiProfileRepository();

      final container = ProviderContainer(
        overrides: [
          authStateProvider.overrideWith(
            (_) => Stream.value(const AppUser(uid: 'uid-1', email: 'u1@example.com')),
          ),
          apiProfileRepositoryProvider.overrideWithValue(fakeRepo),
          masterProfileProvider.overrideWith(
            (_) => MasterProfileNotifier(initialState: null),
          ),
        ],
      );
      addTearDown(container.dispose);
      await container.read(authStateProvider.future);

      final syncManager = container.read(profileSyncProvider);
      final f1 = syncManager.initialCloudFetch('uid-1');
      final f2 = syncManager.initialCloudFetch('uid-1');
      final f3 = syncManager.initialCloudFetch('uid-1');

      expect(fakeRepo.getCalls, 1);

      fakeRepo.completer.complete(
        const UserProfile(
          fullName: 'Budi',
          email: 'budi@example.com',
          photoUrl: 'https://example.com/p.jpg',
        ),
      );

      final results = await Future.wait([f1, f2, f3]);
      expect(results, [true, true, true]);
      expect(fakeRepo.getCalls, 1);
      expect(
        container.read(masterProfileProvider)?.photoUrl,
        'https://example.com/p.jpg',
      );
    });

    test('init + auth emission deduplicates and sign-out resets; ignores stale sign-out/switch result', () async {
      SharedPreferences.setMockInitialValues({});
      final fakeRepo = _QueueApiProfileRepository();
      final authController = StreamController<AppUser?>();
      addTearDown(authController.close);

      final container = ProviderContainer(
        overrides: [
          authStateProvider.overrideWith((_) => authController.stream),
          apiProfileRepositoryProvider.overrideWithValue(fakeRepo),
          masterProfileProvider.overrideWith(
            (_) => MasterProfileNotifier(initialState: null),
          ),
        ],
      );
      addTearDown(container.dispose);

      authController.add(const AppUser(uid: 'uid-1', email: 'u1@example.com'));
      await container.read(authStateProvider.future);

      final syncManager = container.read(profileSyncProvider);
      syncManager.init();
      // Emit same user again while/after init runs — must not trigger a 2nd fetch.
      authController.add(const AppUser(uid: 'uid-1', email: 'u1@example.com'));
      await Future<void>.delayed(Duration.zero);

      expect(fakeRepo.getCalls, 1);
      fakeRepo.completers[0].complete(
        const UserProfile(fullName: 'User One', email: 'one@example.com'),
      );
      await Future<void>.delayed(Duration.zero);
      expect(fakeRepo.getCalls, 1);

      // Sign out resets _lastFetchedUid; re-login fetches again.
      authController.add(null);
      await Future<void>.delayed(Duration.zero);
      authController.add(const AppUser(uid: 'uid-1', email: 'u1@example.com'));
      await Future<void>.delayed(Duration.zero);
      expect(fakeRepo.getCalls, 2);

      // Auth switches away before uid-1 fetch resolves -> stale result discarded.
      authController.add(const AppUser(uid: 'uid-2', email: 'u2@example.com'));
      await Future<void>.delayed(Duration.zero);
      expect(fakeRepo.getCalls, 3);

      fakeRepo.completers[1].complete(
        const UserProfile(fullName: 'Stale One', email: 'stale@example.com'),
      );
      fakeRepo.completers[2].complete(
        const UserProfile(fullName: 'Fresh Two', email: 'two@example.com'),
      );
      await Future<void>.delayed(Duration.zero);

      expect(container.read(masterProfileProvider)?.fullName, 'Fresh Two');
    });
  });

  group('OnboardingFormNotifier.submit photo preservation', () {
    test('preserves existing masterProfile.photoUrl when onboarding form has none', () async {
      const existing = UserProfile(
        fullName: 'Old Name',
        email: 'old@example.com',
        photoUrl: 'https://example.com/existing-photo.jpg',
      );
      SharedPreferences.setMockInitialValues({
        'master_profile_data': jsonEncode(existing.toJson()),
      });

      final container = ProviderContainer(
        overrides: [
          masterProfileProvider.overrideWith(
            (_) => MasterProfileNotifier(initialState: existing),
          ),
        ],
      );
      addTearDown(container.dispose);

      final formNotifier = container.read(onboardingFormProvider.notifier);
      formNotifier.updateName('Budi Santoso');
      formNotifier.updateEmail('budi@example.com');

      await formNotifier.submit();

      final saved = container.read(masterProfileProvider);
      expect(saved?.fullName, 'Budi Santoso');
      expect(saved?.photoUrl, 'https://example.com/existing-photo.jpg');
    });
  });

  group('DraftSyncManager & CompletedCVSyncManager dedupe and auth guards', () {
    test('DraftSyncManager deduplicates init/concurrent fetches, resets on sign-out, and drops stale results', () async {
      SharedPreferences.setMockInitialValues({});
      final fakeRepo = _QueueApiDraftRepository();
      final authController = StreamController<AppUser?>();
      addTearDown(authController.close);

      final container = ProviderContainer(
        overrides: [
          authStateProvider.overrideWith((_) => authController.stream),
          apiDraftRepositoryProvider.overrideWithValue(fakeRepo),
        ],
      );
      addTearDown(container.dispose);
      await container.read(draftsProvider.future);

      authController.add(const AppUser(uid: 'uid-a', email: 'ua@example.com'));
      await container.read(authStateProvider.future);

      final syncManager = container.read(draftSyncProvider);
      syncManager.init();
      final concurrent = syncManager.initialCloudFetch('uid-a');
      authController.add(const AppUser(uid: 'uid-a', email: 'ua@example.com'));
      await Future<void>.delayed(Duration.zero);
      expect(fakeRepo.getCalls, 1);

      // Sign out before uid-a resolves -> returns false and does not save.
      authController.add(null);
      await Future<void>.delayed(Duration.zero);
      fakeRepo.completers[0].complete([
        CVData(
          id: 'draft-stale',
          userProfile: const UserProfile(fullName: 'A', email: 'a@test.com'),
          summary: 's',
          styleId: 'ats',
          jobTitle: 'Old Role',
          createdAt: DateTime(2026, 12, 1),
        ),
      ]);
      expect(await concurrent, isFalse);
      expect(container.read(draftsProvider).valueOrNull, isEmpty);

      // Re-login fetches again after sign-out reset.
      authController.add(const AppUser(uid: 'uid-a', email: 'ua@example.com'));
      await Future<void>.delayed(Duration.zero);
      expect(fakeRepo.getCalls, 2);
      fakeRepo.completers[1].complete([
        CVData(
          id: 'draft-fresh',
          userProfile: const UserProfile(fullName: 'A', email: 'a@test.com'),
          summary: 's',
          styleId: 'ats',
          jobTitle: 'New Role',
          createdAt: DateTime(2026, 12, 2),
        ),
      ]);
      await Future<void>.delayed(Duration.zero);
      expect(container.read(draftsProvider).valueOrNull?.map((d) => d.id), ['draft-fresh']);
    });

    test('CompletedCVSyncManager deduplicates init/concurrent fetches, resets on sign-out, and drops stale results', () async {
      SharedPreferences.setMockInitialValues({});
      final fakeRepo = _QueueApiCompletedCVRepository();
      final authController = StreamController<AppUser?>();
      addTearDown(authController.close);

      final container = ProviderContainer(
        overrides: [
          authStateProvider.overrideWith((_) => authController.stream),
          apiCompletedCVRepositoryProvider.overrideWithValue(fakeRepo),
        ],
      );
      addTearDown(container.dispose);
      await container.read(completedCVProvider.future);

      authController.add(const AppUser(uid: 'uid-a', email: 'ua@example.com'));
      await container.read(authStateProvider.future);

      final syncManager = container.read(completedCVSyncProvider);
      syncManager.init();
      final concurrent = syncManager.initialCloudFetch('uid-a');
      authController.add(const AppUser(uid: 'uid-a', email: 'ua@example.com'));
      await Future<void>.delayed(Duration.zero);
      expect(fakeRepo.getCalls, 1);

      // Auth switches to uid-b before uid-a resolves -> uid-a result dropped, uid-b fetched.
      authController.add(const AppUser(uid: 'uid-b', email: 'ub@example.com'));
      await Future<void>.delayed(Duration.zero);
      expect(fakeRepo.getCalls, 2);

      fakeRepo.completers[0].complete([
        CompletedCV(
          id: 'cv-stale',
          jobTitle: 'Old Role',
          templateId: 'ats',
          pdfPath: '/tmp/stale.pdf',
          generatedAt: DateTime(2026, 12, 1),
        ),
      ]);
      expect(await concurrent, isFalse);

      fakeRepo.completers[1].complete([
        CompletedCV(
          id: 'cv-b',
          jobTitle: 'New Role',
          templateId: 'ats',
          pdfPath: '/tmp/b.pdf',
          generatedAt: DateTime(2026, 12, 2),
        ),
      ]);
      await Future<void>.delayed(Duration.zero);
      expect(
        container.read(completedCVProvider).valueOrNull?.map((c) => c.id),
        ['cv-b'],
      );
    });
  });
}

class _QueueApiProfileRepository extends ApiProfileRepository {
  int getCalls = 0;
  final List<Completer<UserProfile?>> completers = [];

  @override
  Future<UserProfile?> getProfile(String uid) {
    getCalls++;
    final completer = Completer<UserProfile?>();
    completers.add(completer);
    return completer.future;
  }

  @override
  Future<void> saveProfile(String uid, UserProfile profile) async {}
}

class _QueueApiDraftRepository extends ApiDraftRepository {
  int getCalls = 0;
  final List<Completer<List<CVData>>> completers = [];

  @override
  Future<List<CVData>> getDrafts(String uid) {
    getCalls++;
    final completer = Completer<List<CVData>>();
    completers.add(completer);
    return completer.future;
  }

  @override
  Future<void> saveDraft(String uid, CVData draft) async {}

  @override
  Future<void> deleteDraft(String uid, String draftId) async {}
}

class _QueueApiCompletedCVRepository extends ApiCompletedCVRepository {
  int getCalls = 0;
  final List<Completer<List<CompletedCV>>> completers = [];

  @override
  Future<List<CompletedCV>> getCompletedCVs(String uid) {
    getCalls++;
    final completer = Completer<List<CompletedCV>>();
    completers.add(completer);
    return completer.future;
  }

  @override
  Future<void> saveCompletedCV(String uid, CompletedCV cv) async {}

  @override
  Future<void> deleteCompletedCV(String uid, String cvId) async {}
}
