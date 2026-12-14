import 'dart:async';
import 'dart:convert';

import 'package:clever/data/repositories/api_profile_repository.dart';
import 'package:clever/domain/entities/user_profile.dart';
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
          apiProfileRepositoryProvider.overrideWithValue(fakeRepo),
          masterProfileProvider.overrideWith(
            (_) => MasterProfileNotifier(initialState: null),
          ),
        ],
      );
      addTearDown(container.dispose);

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
}
