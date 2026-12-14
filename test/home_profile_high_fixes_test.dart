import 'dart:convert';

import 'package:clever/core/utils/custom_snackbar.dart';
import 'package:clever/data/repositories/api_completed_cv_repository.dart';
import 'package:clever/data/repositories/api_draft_repository.dart';
import 'package:clever/data/repositories/api_profile_repository.dart';
import 'package:clever/domain/entities/app_user.dart';
import 'package:clever/domain/entities/completed_cv.dart';
import 'package:clever/domain/entities/cv_data.dart';
import 'package:clever/domain/entities/subject.dart';
import 'package:clever/domain/entities/user_profile.dart';
import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:clever/presentation/auth/providers/auth_state_provider.dart';
import 'package:clever/presentation/common/widgets/clever/clever_confirm_sheet.dart';
import 'package:clever/presentation/common/widgets/clever/clever_dictate_panel.dart';
import 'package:clever/presentation/common/widgets/clever/clever_nav_action_bar.dart';
import 'package:clever/presentation/drafts/providers/completed_cv_provider.dart';
import 'package:clever/presentation/drafts/providers/completed_cv_sync_provider.dart';
import 'package:clever/presentation/drafts/providers/draft_sync_provider.dart';
import 'package:clever/presentation/drafts/utils/completed_cv_tap_handler.dart';
import 'package:clever/presentation/drafts/widgets/drafts_sheet_helpers.dart';
import 'package:clever/presentation/home/widgets/recent_pdf_card.dart';
import 'package:clever/presentation/onboarding/widgets/clever_panel/clever_subjects_section.dart';
import 'package:clever/presentation/profile/providers/profile_provider.dart';
import 'package:clever/presentation/profile/providers/profile_sync_provider.dart';
import 'package:clever/presentation/profile/widgets/certification_bottom_sheet.dart';
import 'package:clever/presentation/profile/widgets/education_bottom_sheet.dart';
import 'package:clever/presentation/profile/widgets/experience_bottom_sheet.dart';
import 'package:clever/presentation/profile/widgets/profile_photo_uploader.dart';
import 'package:clever/presentation/profile/widgets/skills_bottom_sheet.dart';
import 'package:clever/presentation/profile_settings/widgets/subscription_membership_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _wrapApp(
  Widget child, {
  List<Override> overrides = const [],
  Locale locale = const Locale('en'),
}) {
  return ProviderScope(
    overrides: overrides,
    child: MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: child),
    ),
  );
}

class _FakeApiProfileRepository extends ApiProfileRepository {
  UserProfile? remoteProfile;
  bool shouldThrow = false;
  int saveCalls = 0;

  @override
  Future<UserProfile?> getProfile(String uid) async {
    if (shouldThrow) throw Exception('network error');
    return remoteProfile;
  }

  @override
  Future<void> saveProfile(String uid, UserProfile profile) async {
    if (shouldThrow) throw Exception('network error');
    saveCalls++;
    remoteProfile = profile;
  }
}

class _FakeApiDraftRepository extends ApiDraftRepository {
  List<CVData> remoteDrafts = const [];
  bool shouldThrow = false;

  @override
  Future<List<CVData>> getDrafts(String uid) async {
    if (shouldThrow) throw Exception('network error');
    return remoteDrafts;
  }

  @override
  Future<void> saveDraft(String uid, CVData draft) async {
    if (shouldThrow) throw Exception('network error');
  }

  @override
  Future<void> deleteDraft(String uid, String draftId) async {
    if (shouldThrow) throw Exception('network error');
  }
}

class _FakeApiCompletedCVRepository extends ApiCompletedCVRepository {
  bool shouldThrow = false;

  @override
  Future<List<CompletedCV>> getCompletedCVs(String uid) async {
    if (shouldThrow) throw Exception('network error');
    return const [];
  }
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('SkillsBottomSheet fixes', () {
    testWidgets('supports all 4 SkillCategory values including tools and languages', (
      tester,
    ) async {
      Skill? added;

      await tester.pumpWidget(
        _wrapApp(
          Builder(
            builder: (context) => ElevatedButton(
              onPressed: () async {
                added = await SkillsBottomSheet.show(context, const []);
              },
              child: const Text('OPEN'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('OPEN'));
      await tester.pumpAndSettle();

      expect(find.text('Technical'), findsOneWidget);
      expect(find.text('Soft Skills'), findsOneWidget);
      expect(find.text('Tools & Platforms'), findsOneWidget);
      expect(find.text('Languages'), findsOneWidget);

      await tester.tap(find.text('Tools & Platforms'));
      await tester.pump();

      await tester.enterText(find.byType(TextFormField), 'Docker');
      await tester.pump();

      await tester.tap(find.text("'Docker'"));
      await tester.pumpAndSettle();

      expect(added, const Skill(name: 'Docker', category: SkillCategory.tools));
    });

    testWidgets('prompts unsaved-changes confirmation when dismissing with input', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        _wrapApp(
          Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => SkillsBottomSheet.show(context, const []),
              child: const Text('OPEN'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('OPEN'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField), 'Kubernetes');
      await tester.pump();

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.byType(CleverConfirmSheet), findsOneWidget);
    });
  });

  group('ProfileController validation & refreshed photo sync', () {
    test('saveProfile rejects empty or malformed email and accepts valid email', () async {
      final fakeProfileRepo = _FakeApiProfileRepository();
      final container = ProviderContainer(
        overrides: [
          apiProfileRepositoryProvider.overrideWithValue(fakeProfileRepo),
          authStateProvider.overrideWith((_) => Stream.value(null)),
        ],
      );
      addTearDown(container.dispose);

      final ctrl = container.read(profileControllerProvider.notifier);
      ctrl.updateName('Ada Lovelace');

      ctrl.updateEmail('');
      expect(await ctrl.saveProfile(), isFalse);

      ctrl.updateEmail('not-an-email');
      expect(await ctrl.saveProfile(), isFalse);

      ctrl.updateEmail('ada@example.com');
      expect(await ctrl.saveProfile(), isTrue);
      expect(container.read(masterProfileProvider)?.email, 'ada@example.com');
    });

    test('syncRefreshedPhoto updates baseline without dirtying hasChanges', () async {
      const initial = UserProfile(
        fullName: 'Ada Lovelace',
        email: 'ada@example.com',
        photoUrl: 'https://example.com/expired.jpg',
      );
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
      expect(container.read(profileControllerProvider).hasChanges, isFalse);

      ctrl.syncRefreshedPhoto('https://example.com/fresh.jpg');
      await Future<void>.delayed(Duration.zero);

      final state = container.read(profileControllerProvider);
      expect(state.hasChanges, isFalse);
      expect(state.currentProfile.photoUrl, 'https://example.com/fresh.jpg');
      expect(state.initialProfile?.photoUrl, 'https://example.com/fresh.jpg');
      expect(
        container.read(masterProfileProvider)?.photoUrl,
        'https://example.com/fresh.jpg',
      );

      // Editing another field then discarding keeps the refreshed photo URL.
      ctrl.updateName('Grace Hopper');
      expect(container.read(profileControllerProvider).hasChanges, isTrue);
      ctrl.discardChanges();
      expect(
        container.read(profileControllerProvider).currentProfile.photoUrl,
        'https://example.com/fresh.jpg',
      );
    });
  });

  group('ProfilePhotoUploader empty photoUrl guard', () {
    testWidgets('empty string photoUrl renders fallback person icon cleanly', (
      tester,
    ) async {
      await tester.pumpWidget(_wrapApp(const ProfilePhotoUploader(photoUrl: '')));
      await tester.pump();

      expect(find.byIcon(Icons.person), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('Experience, Education & Certification bottom sheets', () {
    testWidgets('ExperienceBottomSheet blocks saving when startDate is empty', (
      tester,
    ) async {
      Experience? saved;
      await tester.pumpWidget(
        _wrapApp(
          Builder(
            builder: (context) => ElevatedButton(
              onPressed: () async {
                saved = await ExperienceBottomSheet.show(context);
              },
              child: const Text('OPEN'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('OPEN'));
      await tester.pumpAndSettle();

      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'Software Engineer');
      await tester.enterText(fields.at(1), 'Acme');
      await tester.enterText(fields.at(4), 'Shipped mobile apps');
      await tester.pump();

      final saveBtn = find
          .descendant(
            of: find.byType(CleverNavActionBar),
            matching: find.byType(ElevatedButton),
          )
          .last;
      await tester.ensureVisible(saveBtn);
      await tester.tap(saveBtn);
      await tester.pump();

      expect(saved, isNull);
      expect(find.byType(ExperienceBottomSheet), findsOneWidget);
    });

    testWidgets(
      'EducationBottomSheet _isDirty detects same-length subject content edits',
      (tester) async {
        tester.view.physicalSize = const Size(430, 932);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        const existing = Education(
          id: 'edu-1',
          schoolName: 'MIT',
          degree: 'BSc CS',
          startDate: 'Sep 2019',
          description: '',
          subjects: [Subject(name: 'Algorithms', grade: 'A')],
        );

        await tester.pumpWidget(
          _wrapApp(
            Builder(
              builder: (context) => ElevatedButton(
                onPressed: () =>
                    EducationBottomSheet.show(context, existing: existing),
                child: const Text('OPEN'),
              ),
            ),
          ),
        );

        await tester.tap(find.text('OPEN'));
        await tester.pumpAndSettle();

        // Replace the single subject with different content (same length = 1).
        final subjectsSection = tester.widget<CleverSubjectsSection>(
          find.byType(CleverSubjectsSection),
        );
        subjectsSection.onChanged(const [
          Subject(name: 'Compilers', grade: 'A'),
        ]);
        await tester.pump();

        // Back press should now prompt confirmation because subject contents changed.
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();

        expect(find.byType(CleverConfirmSheet), findsOneWidget);
      },
    );

    testWidgets(
      'CertificationBottomSheet coerces numeric LLM parsed JSON values safely',
      (tester) async {
        await tester.pumpWidget(
          _wrapApp(
            Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => CertificationBottomSheet.show(context),
                child: const Text('OPEN'),
              ),
            ),
          ),
        );

        await tester.tap(find.text('OPEN'));
        await tester.pumpAndSettle();

        // Switch to Dictate tab to access CleverDictatePanel.onParsed.
        await tester.tap(find.byIcon(Icons.graphic_eq));
        await tester.pumpAndSettle();

        final panel = tester.widget<CleverDictatePanel>(
          find.byType(CleverDictatePanel),
        );
        panel.onParsed({
          'name': 2026,
          'issuer': 101,
          'date': '2025-06',
          'description': 999,
        });
        await tester.pump();

        expect(tester.takeException(), isNull);
        // Switch back to manual tab and confirm coerced strings populated fields.
        await tester.tap(find.byIcon(Icons.edit_outlined));
        await tester.pumpAndSettle();
        expect(find.text('2026'), findsOneWidget);
        expect(find.text('101'), findsOneWidget);
        expect(find.text('999'), findsOneWidget);
      },
    );
  });

  group('CompletedCVNotifier, RecentPdfCard & tap handler fixes', () {
    test('deleteCompletedCV ignores missing id without throwing StateError', () async {
      final container = ProviderContainer(
        overrides: [
          authStateProvider.overrideWith((_) => Stream.value(null)),
        ],
      );
      addTearDown(container.dispose);

      await container.read(completedCVProvider.future);
      await container
          .read(completedCVProvider.notifier)
          .deleteCompletedCV('non-existent-id');

      expect(container.read(completedCVProvider).value, isEmpty);
    });

    testWidgets('RecentPdfCard shows download overlay and ignores taps while downloading', (
      tester,
    ) async {
      final cv = CompletedCV(
        id: 'cv-dl-1',
        jobTitle: 'Mobile Dev',
        templateId: 'ATS',
        pdfPath: '',
        generatedAt: DateTime(2026, 5, 1),
      );

      await tester.pumpWidget(
        _wrapApp(
          SizedBox(height: 264, child: RecentPdfCard(cv: cv)),
          overrides: [
            downloadingCVsProvider.overrideWith((_) => {'cv-dl-1'}),
          ],
        ),
      );
      await tester.pump();

      expect(find.byType(CompletedCvDownloadOverlay), findsOneWidget);
      expect(find.text('ATS Harvard'), findsOneWidget);
      await tester.tap(find.byType(RecentPdfCard));
      await tester.pump();
      expect(find.byKey(CustomSnackBar.toastKey), findsNothing);
    });

    testWidgets('handleCompletedCVTap shows error feedback when neither local nor remote exists', (
      tester,
    ) async {
      final cv = CompletedCV(
        id: 'cv-orphan',
        jobTitle: 'Orphan CV',
        templateId: 'ATS',
        pdfPath: '',
        generatedAt: DateTime(2026, 5, 1),
      );

      await tester.pumpWidget(
        _wrapApp(
          Consumer(
            builder: (context, ref, _) => ElevatedButton(
              onPressed: () => handleCompletedCVTap(context, ref, cv),
              child: const Text('TAP_ORPHAN'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('TAP_ORPHAN'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      final l10n = AppLocalizations.of(tester.element(find.text('TAP_ORPHAN')))!;
      expect(find.text(l10n.errorGeneric), findsOneWidget);
    });
  });

  group('Sync managers initialCloudFetch return value & cache ordering', () {
    test('initialCloudFetch returns false on API error and true on success', () async {
      final fakeProfileRepo = _FakeApiProfileRepository()..shouldThrow = true;
      final fakeDraftRepo = _FakeApiDraftRepository()..shouldThrow = true;
      final fakeCompletedRepo = _FakeApiCompletedCVRepository()
        ..shouldThrow = true;

      final container = ProviderContainer(
        overrides: [
          apiProfileRepositoryProvider.overrideWithValue(fakeProfileRepo),
          apiDraftRepositoryProvider.overrideWithValue(fakeDraftRepo),
          apiCompletedCVRepositoryProvider.overrideWithValue(fakeCompletedRepo),
          authStateProvider.overrideWith(
            (_) => Stream.value(
              const AppUser(uid: 'u1', email: 'u1@example.com'),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      expect(
        await container.read(profileSyncProvider).initialCloudFetch('u1'),
        isFalse,
      );
      expect(
        await container.read(draftSyncProvider).initialCloudFetch('u1'),
        isFalse,
      );
      expect(
        await container.read(completedCVSyncProvider).initialCloudFetch('u1'),
        isFalse,
      );

      fakeProfileRepo.shouldThrow = false;
      fakeDraftRepo.shouldThrow = false;
      fakeCompletedRepo.shouldThrow = false;

      expect(
        await container.read(profileSyncProvider).initialCloudFetch('u1'),
        isTrue,
      );
      expect(
        await container.read(draftSyncProvider).initialCloudFetch('u1'),
        isTrue,
      );
      expect(
        await container.read(completedCVSyncProvider).initialCloudFetch('u1'),
        isTrue,
      );
    });

    test('ProfileSyncManager awaits persisted cache before comparing in syncProfileNow', () async {
      const profile = UserProfile(
        fullName: 'Ada Lovelace',
        email: 'ada@example.com',
      );
      SharedPreferences.setMockInitialValues({
        'master_profile_data': jsonEncode(profile.toJson()),
        'last_synced_profile_json': jsonEncode(profile.toJson()),
      });

      final fakeProfileRepo = _FakeApiProfileRepository();
      final container = ProviderContainer(
        overrides: [
          apiProfileRepositoryProvider.overrideWithValue(fakeProfileRepo),
          masterProfileProvider.overrideWith(
            (_) => MasterProfileNotifier(initialState: profile),
          ),
          authStateProvider.overrideWith(
            (_) => Stream.value(
              const AppUser(uid: 'u1', email: 'ada@example.com'),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      // Calling syncProfileNow immediately (without waiting for init cache load)
      // must load persisted cache first and skip redundant upload.
      await container.read(profileSyncProvider).syncProfileNow();
      expect(fakeProfileRepo.saveCalls, 0);
    });
  });

  group('SubscriptionMembershipCard error state', () {
    testWidgets('renders error state with retry instead of Free (0/2) when hasError is true', (
      tester,
    ) async {
      var retried = false;

      await tester.pumpWidget(
        _wrapApp(
          SubscriptionMembershipCard(
            isLoading: false,
            hasError: true,
            onRetry: () => retried = true,
            isSubscribed: false,
            subscriptionExpiry: null,
            subscriptionType: null,
            usedFreeExports: 0,
            maxFreeExports: 2,
            onUpgrade: () {},
            onManagePlan: () {},
            onOpenHistory: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      final l10n = AppLocalizations.of(
        tester.element(find.byType(SubscriptionMembershipCard)),
      )!;
      expect(find.text(l10n.subscriptionPlanFree), findsNothing);
      expect(find.text(l10n.errorGeneric), findsOneWidget);
      expect(find.text(l10n.retry), findsOneWidget);

      await tester.tap(find.text(l10n.retry));
      await tester.pump();
      expect(retried, isTrue);
    });
  });
}
