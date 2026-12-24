import 'package:clever/domain/entities/tailored_cv_result.dart';
import 'package:clever/domain/entities/user_profile.dart';
import 'package:clever/domain/utils/profile_merger.dart';
import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:clever/presentation/auth/providers/auth_state_provider.dart';
import 'package:clever/presentation/common/widgets/clever/clever_form_toggle.dart';
import 'package:clever/presentation/common/widgets/clever/clever_nav_action_bar.dart';
import 'package:clever/presentation/common/widgets/clever/clever_pill.dart';
import 'package:clever/presentation/cv/pages/user_data_form_page.dart';
import 'package:clever/presentation/profile/providers/profile_provider.dart';
import 'package:clever/presentation/profile/widgets/education_bottom_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('ProfileMerger Indonesian degree tier separation', () {
    test('keeps D3 and S1 at the same university as separate entries', () {
      const current = UserProfile(
        fullName: 'Budi',
        email: 'budi@test.com',
        education: [
          Education(
            id: 'edu-d3',
            degree: 'D3 Teknik Informatika',
            schoolName: 'Politeknik Negeri Bandung',
            startDate: '2018-08',
            endDate: '2021-07',
          ),
        ],
      );
      const incoming = UserProfile(
        fullName: 'Budi',
        email: 'budi@test.com',
        education: [
          Education(
            id: 'edu-s1',
            degree: 'S1 Teknik Informatika',
            schoolName: 'Politeknik Negeri Bandung',
            startDate: '2021-08',
            endDate: '2023-07',
          ),
        ],
      );

      final merged = ProfileMerger.merge(current, incoming);
      expect(merged.education.length, 2);
      expect(
        merged.education.map((e) => e.degree),
        ['D3 Teknik Informatika', 'S1 Teknik Informatika'],
      );
    });

    test('keeps S1 Keperawatan and Profesi Ners at the same university separate', () {
      const current = UserProfile(
        fullName: 'Nadia',
        email: 'nadia@test.com',
        education: [
          Education(
            id: 'edu-s1',
            degree: 'S1 Ilmu Keperawatan',
            schoolName: 'Universitas Padjadjaran',
            startDate: '2019-08',
            endDate: '2023-07',
          ),
        ],
      );
      const incoming = UserProfile(
        fullName: 'Nadia',
        email: 'nadia@test.com',
        education: [
          Education(
            id: 'edu-prof',
            degree: 'Profesi Ners',
            schoolName: 'Universitas Padjadjaran',
            startDate: '2023-09',
            endDate: '2024-09',
          ),
        ],
      );

      final merged = ProfileMerger.merge(current, incoming);
      expect(merged.education.length, 2);
      expect(
        merged.education.map((e) => e.degree),
        ['S1 Ilmu Keperawatan', 'Profesi Ners'],
      );
    });
  });

  group('Entity missing startDate safety', () {
    test('Experience.fromJson and Education.fromJson default missing startDate to empty string, not 2000-01', () {
      final exp = Experience.fromJson({
        'id': 'exp-1',
        'jobTitle': 'Intern',
        'companyName': 'Acme',
        'description': 'Built UI',
      });
      final edu = Education.fromJson({
        'id': 'edu-1',
        'degree': 'S1 Teknik Informatika',
        'schoolName': 'ITS',
      });

      expect(exp.startDate, '');
      expect(edu.startDate, '');
    });
  });

  group('EducationBottomSheet degree tier chips & date hints', () {
    testWidgets('renders tier chips, prefixes/replaces degree tiers, and shows clear start/end hints', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      late AppLocalizations l10n;
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('id'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Builder(
              builder: (context) {
                l10n = AppLocalizations.of(context)!;
                return ElevatedButton(
                  onPressed: () => EducationBottomSheet.show(context),
                  child: const Text('OPEN_EDU'),
                );
              },
            ),
          ),
        ),
      );

      await tester.tap(find.text('OPEN_EDU'));
      await tester.pumpAndSettle();

      for (final tier in const ['SMA/SMK', 'D3', 'D4', 'S1', 'Profesi', 'S2', 'S3']) {
        expect(find.widgetWithText(CleverPill, tier), findsOneWidget);
      }

      expect(find.text(l10n.startDate), findsOneWidget);
      expect(find.text(l10n.untilNow), findsOneWidget);

      final degreeField = find.widgetWithText(TextFormField, l10n.degree);
      await tester.enterText(degreeField, 'Teknik Informatika');
      await tester.pump();

      await tester.tap(find.widgetWithText(CleverPill, 'S1'));
      await tester.pump();
      expect(
        tester.widget<TextFormField>(degreeField).controller!.text,
        'S1 Teknik Informatika',
      );

      await tester.tap(find.widgetWithText(CleverPill, 'Profesi'));
      await tester.pump();
      expect(
        tester.widget<TextFormField>(degreeField).controller!.text,
        'Profesi Teknik Informatika',
      );
    });

    testWidgets(
      'keeps toggle, title, and nav bar pinned while form body scrolls on 390x700',
      (tester) async {
        tester.view.physicalSize = const Size(390, 700);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        late AppLocalizations l10n;
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              locale: const Locale('id'),
              home: Scaffold(
                body: Builder(
                  builder: (context) {
                    l10n = AppLocalizations.of(context)!;
                    return TextButton(
                      onPressed: () => EducationBottomSheet.show(context),
                      child: const Text('OPEN_EDU'),
                    );
                  },
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('OPEN_EDU'));
        await tester.pumpAndSettle();

        final toggleBefore = tester.getTopLeft(find.byType(CleverFormToggle));
        final titleBefore = tester.getTopLeft(find.text(l10n.addEducation));
        final navBefore = tester.getTopLeft(find.byType(CleverNavActionBar));

        await tester.drag(
          find.byType(SingleChildScrollView).first,
          const Offset(0, -300),
        );
        await tester.pumpAndSettle();

        expect(
          tester.getTopLeft(find.byType(CleverFormToggle)).dy,
          toggleBefore.dy,
        );
        expect(
          tester.getTopLeft(find.text(l10n.addEducation)).dy,
          titleBefore.dy,
        );
        expect(
          tester.getTopLeft(find.byType(CleverNavActionBar)).dy,
          navBefore.dy,
        );
        expect(tester.takeException(), isNull);
      },
    );
  });

  group('UserDataFormPage scoped Career Bank write-back', () {
    testWidgets(
      'saving Summary does not pollute masterProfile, and saving Contact updates only contact fields',
      (tester) async {
        tester.view.physicalSize = const Size(600, 932);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        const master = UserProfile(
          fullName: 'Raka Pratama',
          email: 'raka@test.com',
          location: 'Bandung',
          experience: [],
          education: [
            Education(
              id: 'edu-1',
              degree: 'S1 Teknik Informatika',
              schoolName: 'ITB',
              startDate: '2020-08',
              endDate: '2024-07',
            ),
          ],
          skills: [Skill(name: 'Dart', category: SkillCategory.technical)],
        );

        final tailored = TailoredCVResult(
          profile: master.copyWith(
            experience: const [
              Experience(
                id: 'tailored-exp',
                jobTitle: 'Tailored Role',
                companyName: 'Tailored Co',
                startDate: '2023-01',
                description: 'AI tailored text',
              ),
            ],
            skills: const [
              Skill(name: 'Dart', category: SkillCategory.technical),
              Skill(name: 'Kubernetes', category: SkillCategory.tools),
            ],
          ),
          summary: 'Original AI summary',
        );

        final container = ProviderContainer(
          overrides: [
            authStateProvider.overrideWith((ref) => Stream.value(null)),
          ],
        );
        addTearDown(container.dispose);
        await container.read(masterProfileProvider.notifier).saveProfile(master);

        late AppLocalizations l10n;
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              locale: const Locale('en'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Builder(
                builder: (context) {
                  l10n = AppLocalizations.of(context)!;
                  return UserDataFormPage(tailoredResult: tailored);
                },
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // 1. Open Summary sheet, edit, tap Save -> Career Bank must stay untouched!
        await tester.ensureVisible(find.text(l10n.professionalSummary));
        await tester.pumpAndSettle();
        await tester.tap(find.text(l10n.professionalSummary));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextFormField), 'Edited summary');
        await tester.tap(find.text(l10n.save));
        await tester.pumpAndSettle();

        expect(container.read(masterProfileProvider), master);

        // 2. Open Personal Info sheet, change fullName, tap Save -> ONLY contact updates,
        // tailored experience & Kubernetes skill do NOT leak into Career Bank!
        await tester.ensureVisible(find.text(l10n.personalInfo));
        await tester.pumpAndSettle();
        await tester.tap(find.text(l10n.personalInfo));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.widgetWithText(TextFormField, l10n.fullName),
          'Raka Pratama Putra',
        );
        await tester.tap(find.text(l10n.save));
        await tester.pumpAndSettle();

        final updatedMaster = container.read(masterProfileProvider)!;
        expect(updatedMaster.fullName, 'Raka Pratama Putra');
        expect(updatedMaster.experience, isEmpty);
        expect(updatedMaster.skills, master.skills);
        expect(updatedMaster.education, master.education);
      },
    );
  });
}
