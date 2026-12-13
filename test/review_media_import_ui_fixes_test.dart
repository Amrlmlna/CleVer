import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:clever/presentation/common/widgets/clever/clever_media_sheet.dart';
import 'package:clever/presentation/cv/providers/cv_generation_provider.dart';
import 'package:clever/presentation/cv/widgets/form/user_data_form_content.dart';
import 'package:clever/presentation/cv/widgets/job/job_output_language_selector.dart';
import 'package:clever/presentation/profile/widgets/import_cv_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _wrapApp(Widget child, {Locale locale = const Locale('en')}) {
  return ProviderScope(
    child: MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: child),
    ),
  );
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
    'UserDataFormContent places professionalSummary at the very top of review rows',
    (tester) async {
      final nameCtrl = TextEditingController(text: 'Budi Santoso');
      final emailCtrl = TextEditingController(text: 'budi@example.com');
      final phoneCtrl = TextEditingController();
      final locationCtrl = TextEditingController();
      final summaryCtrl = TextEditingController(text: 'Senior mobile engineer');
      final birthCtrl = TextEditingController();
      final genderCtrl = TextEditingController();

      addTearDown(() {
        nameCtrl.dispose();
        emailCtrl.dispose();
        phoneCtrl.dispose();
        locationCtrl.dispose();
        summaryCtrl.dispose();
        birthCtrl.dispose();
        genderCtrl.dispose();
      });

      await tester.pumpWidget(
        _wrapApp(
          SingleChildScrollView(
            child: UserDataFormContent(
              tailoredResult: null,
              nameController: nameCtrl,
              emailController: emailCtrl,
              phoneController: phoneCtrl,
              locationController: locationCtrl,
              summaryController: summaryCtrl,
              birthDateController: birthCtrl,
              genderController: genderCtrl,
              experience: const [],
              education: const [],
              skills: const [],
              certifications: const [],
              onExperienceChanged: (_) {},
              onEducationChanged: (_) {},
              onSkillsChanged: (_) {},
              onCertificationsChanged: (_) {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final context = tester.element(find.byType(UserDataFormContent));
      final l10n = AppLocalizations.of(context)!;

      final summaryTop = tester.getTopLeft(find.text(l10n.professionalSummary)).dy;
      final personalTop = tester.getTopLeft(find.text(l10n.personalInfo)).dy;
      final expTop = tester.getTopLeft(find.text(l10n.workExperience)).dy;
      final eduTop = tester.getTopLeft(find.text(l10n.educationHistory)).dy;
      final certTop =
          tester.getTopLeft(find.text(l10n.certificationsLicenses)).dy;
      final skillsTop = tester.getTopLeft(find.text(l10n.skills)).dy;

      expect(summaryTop, lessThan(personalTop));
      expect(personalTop, lessThan(expTop));
      expect(expTop, lessThan(eduTop));
      expect(eduTop, lessThan(certTop));
      expect(certTop, lessThan(skillsTop));
    },
  );

  testWidgets(
    'showCleverMediaSheet camera/gallery sub-sheet renders two CleverUploadCards with custom captions',
    (tester) async {
      final picked = <ImageSource>[];

      await tester.pumpWidget(
        _wrapApp(
          Builder(
            builder: (context) {
              final l10n = AppLocalizations.of(context)!;
              return Center(
                child: ElevatedButton(
                  onPressed: () => showCleverMediaSheet(
                    context,
                    title: l10n.scanJobPosting,
                    subtitle: l10n.jobListScannerHint,
                    cameraHint: l10n.jobScanCameraHint,
                    galleryHint: l10n.jobScanGalleryHint,
                    onPickImage: picked.add,
                    onPickFile: () {},
                  ),
                  child: const Text('open'),
                ),
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      final btnContext = tester.element(find.text('open'));
      final l10n = AppLocalizations.of(btnContext)!;

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      await tester.tap(find.text(l10n.cleverUploadPhoto));
      await tester.pumpAndSettle();

      expect(find.byType(CleverUploadCard), findsNWidgets(2));
      expect(find.text(l10n.camera), findsOneWidget);
      expect(find.text(l10n.jobScanCameraHint), findsOneWidget);
      expect(find.text(l10n.gallery), findsOneWidget);
      expect(find.text(l10n.jobScanGalleryHint), findsOneWidget);

      await tester.tap(find.text(l10n.camera));
      await tester.pumpAndSettle();
      expect(picked, [ImageSource.camera]);

      // Re-open and test gallery selection.
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.cleverUploadPhoto));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.gallery));
      await tester.pumpAndSettle();
      expect(picked, [ImageSource.camera, ImageSource.gallery]);
    },
  );

  testWidgets(
    'ImportCVButton displays document scanner icon instead of add icon',
    (tester) async {
      await tester.pumpWidget(
        _wrapApp(
          ImportCVButton(onImportSuccess: (_) {}),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.document_scanner_rounded), findsOneWidget);
      expect(find.byIcon(Icons.add_rounded), findsNothing);
    },
  );

  testWidgets(
    'JobOutputLanguageSelector displays localized language options in English and Indonesian',
    (tester) async {
      await tester.pumpWidget(
        _wrapApp(
          const Padding(
            padding: EdgeInsets.all(16),
            child: JobOutputLanguageSelector(),
          ),
          locale: const Locale('en'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('auto'), findsOneWidget);
      expect(find.text('english'), findsOneWidget);
      expect(find.text('indonesian'), findsOneWidget);
      expect(find.text('Bahasa'), findsNothing);

      final container = ProviderScope.containerOf(
        tester.element(find.byType(JobOutputLanguageSelector)),
      );
      await tester.tap(find.text('english'));
      await tester.pumpAndSettle();
      expect(
        container.read(cvCreationProvider).tailoringOptions.outputLanguage,
        'en',
      );

      await tester.tap(find.text('indonesian'));
      await tester.pumpAndSettle();
      expect(
        container.read(cvCreationProvider).tailoringOptions.outputLanguage,
        'id',
      );

      await tester.pumpWidget(
        _wrapApp(
          const Padding(
            padding: EdgeInsets.all(16),
            child: JobOutputLanguageSelector(),
          ),
          locale: const Locale('id'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('otomatis'), findsOneWidget);
      expect(find.text('inggris'), findsOneWidget);
      expect(find.text('indonesia'), findsOneWidget);
      expect(find.text('Bahasa'), findsNothing);
      expect(find.text('English'), findsNothing);
    },
  );
}
