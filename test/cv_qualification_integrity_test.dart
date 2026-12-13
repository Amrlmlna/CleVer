import 'package:clever/domain/entities/job_input.dart';
import 'package:clever/domain/entities/tailor_analysis.dart';
import 'package:clever/domain/entities/tailored_cv_result.dart';
import 'package:clever/domain/entities/user_profile.dart';
import 'package:clever/domain/utils/profile_merger.dart';
import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:clever/presentation/auth/providers/auth_state_provider.dart';
import 'package:clever/presentation/common/widgets/clever/clever_skill_chip.dart';
import 'package:clever/presentation/cv/pages/user_data_form_page.dart';
import 'package:clever/presentation/cv/providers/cv_generation_provider.dart';
import 'package:clever/presentation/cv/utils/cv_review_bank_edit.dart';
import 'package:clever/presentation/cv/widgets/review/analisis_ai_card.dart';
import 'package:clever/presentation/drafts/providers/draft_provider.dart';
import 'package:clever/presentation/profile/models/profile_section_data.dart';
import 'package:clever/presentation/profile/providers/master_profile_provider.dart';
import 'package:firebase_core/firebase_core.dart';
// ignore: depend_on_referenced_packages
import 'package:firebase_core_platform_interface/test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _profile = UserProfile(
  fullName: 'Candidate',
  email: 'candidate@example.test',
);
const _job = Experience(
  id: 'job-one',
  jobTitle: 'Junior Software Developer',
  companyName: 'Company',
  startDate: '2023-01',
  endDate: '2024-01',
  description: 'Original description',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setupFirebaseCoreMocks();
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await dotenv.load(fileName: '.env');
    await Firebase.initializeApp();
  });
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test(
    'keeps D3, D4, S1 and Profesi separate while re-importing the same D4',
    () {
      const d3 = Education(
        id: 'd3',
        degree: 'D3 Sistem Informasi',
        schoolName: 'Kampus Contoh',
        startDate: '2017-08',
        endDate: '2020-06',
        gpa: '3.10',
      );
      const d4 = Education(
        id: 'd4',
        degree: 'D4 Sistem Informasi',
        schoolName: 'Kampus Contoh',
        startDate: '2020-08',
        endDate: '2022-07',
        gpa: '3.45',
      );
      const s1 = Education(
        id: 's1',
        degree: 'S1 Sistem Informasi',
        schoolName: 'Kampus Contoh',
        startDate: '2020-08',
        endDate: '2022-07',
        gpa: '3.80',
      );
      const profesi = Education(
        id: 'profesi',
        degree: 'Profesi Ners',
        schoolName: 'Kampus Contoh',
        startDate: '2024-08',
      );

      final older = _profile.copyWith(education: [d3, d4]);
      final newer = _profile.copyWith(education: [s1, profesi]);
      final merged = ProfileMerger.merge(older, newer);
      expect(merged.education, [d3, d4, s1, profesi]);
      expect(ProfileMerger.merge(newer, older).education, [
        s1,
        profesi,
        d3,
        d4,
      ]);

      final reimport = _profile.copyWith(
        education: [
          d4.copyWith(
            id: 'reimport-d4',
            startDate: '2020',
            schoolName: 'Kampus Conto',
          ),
        ],
      );
      expect(
        ProfileMerger.merge(
          merged,
          reimport,
        ).education.map((entry) => entry.id),
        ['d3', 'd4', 's1', 'profesi'],
      );
    },
  );

  test(
    'applies only user-edited fields to the latest matching bank record',
    () {
      final bankAtOpen = _profile.copyWith(
        experience: [
          _job,
          _job.copyWith(id: 'another'),
        ],
      );
      final updatedBank = bankAtOpen.copyWith(
        experience: [
          _job.copyWith(companyName: 'Synced employer'),
          bankAtOpen.experience.last,
        ],
      );
      final tailored = _job.copyWith(description: 'Generated copy in draft');
      final edited = Experience(
        id: tailored.id,
        jobTitle: 'Developer',
        companyName: tailored.companyName,
        startDate: tailored.startDate,
        description: tailored.description,
      );
      final draftOnly = _job.copyWith(
        id: 'draft-only',
        companyName: 'Draft employer',
      );
      final added = _job.copyWith(id: 'new', companyName: 'New employer');
      final result = applyCvReviewBankEdit(
        bank: updatedBank,
        bankAtOpen: bankAtOpen,
        before: _profile.copyWith(
          experience: [tailored, draftOnly, bankAtOpen.experience.last],
        ),
        after: _profile.copyWith(
          experience: [
            edited,
            draftOnly.copyWith(jobTitle: 'Intern'),
            added,
          ],
        ),
        section: SectionType.experience,
      );
      expect(result.experience.map((entry) => entry.id), [
        _job.id,
        'another',
        'new',
      ]);
      final saved = result.experience.first;
      expect(saved.jobTitle, 'Developer');
      expect(saved.endDate, isNull);
      expect(saved.description, _job.description);
      expect(saved.companyName, 'Synced employer');
    },
  );

  testWidgets(
    'saving contact in a resumed CV leaves unrelated jobs in the draft',
    (tester) async {
      final role = _job.copyWith(id: 'draft-only');
      final container = await _openReview(
        tester,
        _profile.copyWith(experience: [role]),
      );
      await tester.tap(find.text('contact information'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextFormField).first,
        'Corrected Candidate',
      );
      await tester.tap(find.text('save'));
      await tester.pumpAndSettle();

      final bank = container.read(masterProfileProvider)!;
      expect(bank.fullName, 'Corrected Candidate');
      expect(bank.experience, isEmpty);
      final drafts = await container.read(draftRepositoryProvider).getDrafts();
      expect(drafts.single.userProfile.experience, [role]);
    },
  );

  test(
    'an incomplete draft does not clear required Career Bank contact fields',
    () {
      final result = applyCvReviewBankEdit(
        bank: _profile,
        bankAtOpen: _profile,
        before: _profile,
        after: _profile.copyWith(fullName: '', email: ' ', location: 'Bandung'),
        section: SectionType.personalInfo,
      );
      expect(result.fullName, _profile.fullName);
      expect(result.email, _profile.email);
      expect(result.location, 'Bandung');
    },
  );

  testWidgets('Continue keeps skills empty in the saved draft', (tester) async {
    final container = await _openReview(tester, _profile);
    await tester.tap(find.text('continue: choose template'));
    await tester.pumpAndSettle();

    expect(container.read(cvCreationProvider).userProfile?.skills, isEmpty);
    final drafts = await container.read(draftRepositoryProvider).getDrafts();
    expect(drafts.single.userProfile.skills, isEmpty);
  });

  testWidgets(
    'editing assessed evidence invalidates the saved and displayed analysis',
    (tester) async {
      const analysis = TailorAnalysis(
        naturalResponse: 'SQL is documented.',
        requirementChecks: [
          RequirementCheck(field: 'Skills', isMet: true, message: 'SQL'),
        ],
        unassessedRequirements: [],
      );
      final container = await _openReview(
        tester,
        _profile.copyWith(skills: [const Skill(name: 'SQL')]),
        analysis: analysis,
      );
      expect(find.byType(AnalisisAiCard), findsOneWidget);
      await tester.tap(find.text('skills'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(CleverSkillChip),
          matching: find.byIcon(Icons.close),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('save'));
      await tester.pumpAndSettle();

      expect(find.byType(AnalisisAiCard), findsNothing);
      final drafts = await container.read(draftRepositoryProvider).getDrafts();
      expect(drafts.single.analysis, isNull);
      expect(drafts.single.userProfile.skills, isEmpty);
    },
  );

  testWidgets('scoped analysis shows only assessed checks in the score', (
    tester,
  ) async {
    final analysis = TailorAnalysis.fromJson({
      'naturalResponse': 'Review the education requirement.',
      'requirementChecks': [
        {'field': 'Skills', 'isMet': true, 'message': 'Documented SQL'},
        {'field': 'YOE', 'isMet': 'false', 'message': 'Malformed old check'},
      ],
      'unassessedRequirements': [
        {'field': 'Education', 'message': 'Named professional licence'},
      ],
    });
    expect(TailorAnalysis.fromJson(analysis.toJson()), analysis);
    await tester.pumpWidget(
      _localized(Scaffold(body: AnalisisAiCard(analysis: analysis))),
    );
    await tester.pumpAndSettle();
    expect(find.text('matches 1 of 1 assessed requirements'), findsOneWidget);
    expect(find.text('matches 1 of 1 requirements'), findsNothing);
  });
}

Future<ProviderContainer> _openReview(
  WidgetTester tester,
  UserProfile draft, {
  TailorAnalysis? analysis,
}) async {
  tester.view.physicalSize = const Size(900, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final container = ProviderContainer(
    overrides: [authStateProvider.overrideWith((ref) => Stream.value(null))],
  );
  addTearDown(container.dispose);
  await container.read(masterProfileProvider.notifier).saveProfile(_profile);
  container
      .read(cvCreationProvider.notifier)
      .startNewCV(JobInput(jobTitle: 'Fixture vacancy'));
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: _localized(
        UserDataFormPage(
          tailoredResult: TailoredCVResult(
            profile: draft,
            summary: 'Documented summary',
            analysis: analysis,
            fromDraft: true,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

MaterialApp _localized(Widget home) => MaterialApp(
  locale: const Locale('en'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: home,
);
