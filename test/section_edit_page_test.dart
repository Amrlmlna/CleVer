import 'dart:convert';

import 'package:clever/domain/entities/user_profile.dart';
import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:clever/presentation/common/widgets/location_picker.dart';
import 'package:clever/presentation/common/widgets/voice_input_pill.dart';
import 'package:clever/presentation/profile/models/profile_section_data.dart';
import 'package:clever/presentation/profile/pages/section_edit_page.dart';
import 'package:clever/presentation/profile/widgets/personal_info_form.dart';
import 'package:clever/presentation/profile/widgets/skills_bottom_sheet.dart';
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
    SharedPreferences.setMockInitialValues({
      'master_profile_data': jsonEncode(
        UserProfile(
          fullName: 'Ada Lovelace',
          email: 'ada@example.com',
          experience: List.generate(
            12,
            (i) => Experience(
              id: 'exp-$i',
              jobTitle: 'Engineer $i',
              companyName: 'Company $i',
              startDate: 'Jan 2020',
              description: 'Built systems $i',
            ),
          ),
        ).toJson(),
      ),
    });
  });

  testWidgets(
    'personalInfo SectionEditPage renders PersonalInfoForm without VoiceInputPill or mic icons',
    (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Builder(
              builder: (context) {
                final l10n = AppLocalizations.of(context)!;
                final section = ProfileSectionData.forType(
                  SectionType.personalInfo,
                  l10n,
                );
                return SectionEditPage(
                  title: section.title,
                  icon: section.icon,
                  bgColor: section.bgColor,
                  textColor: section.textColor,
                  iconBgColor: section.iconBgColor,
                  iconColor: section.iconColor,
                  sectionType: section.type,
                );
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(PersonalInfoForm), findsOneWidget);
      expect(find.byType(VoiceInputPill), findsNothing);
      expect(find.byIcon(Icons.mic_none_rounded), findsNothing);
      expect(find.byIcon(Icons.mic_none), findsNothing);
    },
  );

  testWidgets(
    'SectionEditPage.push pushes onto root navigator above extendBody navbar and scrolls to bottom item',
    (tester) async {
      tester.view.physicalSize = const Size(400, 700);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              extendBody: true,
              bottomNavigationBar: const SizedBox(
                height: 80,
                child: Center(child: Text('FLOATING_NAVBAR')),
              ),
              body: Navigator(
                onGenerateRoute: (_) => MaterialPageRoute<void>(
                  builder: (nestedContext) => Center(
                    child: ElevatedButton(
                      onPressed: () {
                        final l10n = AppLocalizations.of(nestedContext)!;
                        SectionEditPage.push(
                          nestedContext,
                          ProfileSectionData.forType(
                            SectionType.experience,
                            l10n,
                          ),
                        );
                      },
                      child: const Text('OPEN_EXPERIENCE'),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('OPEN_EXPERIENCE'));
      await tester.pumpAndSettle();

      // Pushed onto the root navigator so the nested Scaffold's bottom navbar
      // is completely covered / offstage and does not obscure the page.
      expect(find.byType(SectionEditPage), findsOneWidget);
      expect(find.text('FLOATING_NAVBAR').hitTestable(), findsNothing);

      // Verify scrolling reaches the last item in the category list.
      await tester.scrollUntilVisible(
        find.text('Engineer 11'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Engineer 11'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pumpAndSettle();
      expect(find.byType(SectionEditPage), findsNothing);
    },
  );

  testWidgets(
    'personalInfo SectionEditPage scrolls down to LocationPicker on compact viewport',
    (tester) async {
      tester.view.physicalSize = const Size(560, 560);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Builder(
              builder: (context) {
                final l10n = AppLocalizations.of(context)!;
                final section = ProfileSectionData.forType(
                  SectionType.personalInfo,
                  l10n,
                );
                return SectionEditPage(
                  title: section.title,
                  icon: section.icon,
                  bgColor: section.bgColor,
                  textColor: section.textColor,
                  iconBgColor: section.iconBgColor,
                  iconColor: section.iconColor,
                  sectionType: section.type,
                );
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.byType(LocationPicker),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.byType(LocationPicker), findsOneWidget);
    },
  );

  testWidgets(
    'SkillsBottomSheet.show renders inside SingleChildScrollView without overflow on compact viewport',
    (tester) async {
      tester.view.physicalSize = const Size(430, 380);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Builder(
              builder: (context) => Center(
                child: ElevatedButton(
                  onPressed: () => SkillsBottomSheet.show(context, const []),
                  child: const Text('OPEN_SKILLS'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('OPEN_SKILLS'));
      await tester.pumpAndSettle();

      expect(find.byType(SkillsBottomSheet), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(SkillsBottomSheet),
          matching: find.byType(SingleChildScrollView),
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );
}
