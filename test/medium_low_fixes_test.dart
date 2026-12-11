import 'dart:async';
import 'dart:convert';

import 'package:clever/data/datasources/remote_cv_datasource.dart';
import 'package:clever/data/datasources/remote_job_datasource.dart';
import 'package:clever/data/datasources/remote_library_datasource.dart';
import 'package:clever/data/datasources/remote_template_datasource.dart';
import 'package:clever/domain/entities/completed_cv.dart';
import 'package:clever/domain/entities/user_profile.dart';
import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:clever/presentation/auth/providers/auth_state_provider.dart';
import 'package:clever/presentation/common/widgets/clever/clever_confirm_sheet.dart';
import 'package:clever/presentation/common/widgets/university_picker.dart';
import 'package:clever/presentation/dashboard/widgets/floating_action_circle.dart';
import 'package:clever/presentation/drafts/widgets/workspace_pdf_row.dart';
import 'package:go_router/go_router.dart';
import 'package:clever/presentation/legal/data/clever_legal_doc.dart';
import 'package:clever/presentation/legal/pages/clever_legal_page.dart';
import 'package:clever/presentation/onboarding/providers/onboarding_provider.dart';
import 'package:clever/presentation/onboarding/widgets/clever_panel/clever_header_step.dart';
import 'package:clever/presentation/onboarding/widgets/clever_panel/clever_method_choice_step.dart';
import 'package:clever/presentation/profile/widgets/education_list_form.dart';
import 'package:clever/presentation/profile/widgets/experience_bottom_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _wrapApp(
  Widget child, {
  List<Override> overrides = const [],
}) {
  return ProviderScope(
    overrides: [
      authStateProvider.overrideWith((ref) => Stream.value(null)),
      ...overrides,
    ],
    child: MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: child),
    ),
  );
}

class _NoopNavShell extends Fake implements StatefulNavigationShell {
  @override
  int get currentIndex => 0;

  @override
  String toString({DiagnosticLevel minLevel = DiagnosticLevel.info}) =>
      '_NoopNavShell';
}

class _TrackingByteStreamClient extends http.BaseClient {
  bool drained = false;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final stream = http.ByteStream(
      Stream<List<int>>.fromIterable([utf8.encode('{"ok":true}')]).transform(
        StreamTransformer<List<int>, List<int>>.fromHandlers(
          handleDone: (sink) {
            drained = true;
            sink.close();
          },
        ),
      ),
    );
    return http.StreamedResponse(stream, 200);
  }
}

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await dotenv.load(fileName: '.env');
    // Mock Firebase Auth method channels if needed by any helper
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/firebase_core'),
          (call) async => null,
        );
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Wave 3 MEDIUM & LOW fixes', () {
    testWidgets('CleverLegalPage switches doc in-place without Navigator exception', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrapApp(const CleverLegalPage(doc: CleverLegalDoc.privacy)),
      );
      await tester.pump(const Duration(milliseconds: 200));

      final l10n = AppLocalizations.of(
        tester.element(find.byType(CleverLegalPage)),
      )!;

      final switchBtn = find.text(l10n.legalSwitchToTerms);
      await tester.ensureVisible(switchBtn);
      await tester.tap(switchBtn);
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.text(l10n.legalSwitchToPrivacy), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('EducationListForm renders GPA even when description and subjects are empty', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrapApp(
          EducationListForm(
            education: const [
              Education(
                id: 'e1',
                schoolName: 'ITB',
                degree: 'S1',
                startDate: '2020-09',
                gpa: '3.92',
                description: '',
                subjects: [],
              ),
            ],
            onChanged: (_) {},
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.text('GPA 3.92'), findsOneWidget);
    });

    testWidgets('UniversityPicker preserves cursor at end while typing', (
      tester,
    ) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);

      await tester.pumpWidget(_wrapApp(UniversityPicker(controller: controller)));
      await tester.enterText(find.byType(TextFormField), 'Institut');
      await tester.pump();

      expect(controller.text, 'Institut');
      expect(controller.selection.baseOffset, 'Institut'.length);
    });

    testWidgets('ExperienceBottomSheet preserves fingerprint and clears endDate back to Present', (
      tester,
    ) async {
      const existing = Experience(
        id: 'exp-9',
        jobTitle: 'Backend Dev',
        companyName: 'Acme',
        startDate: 'Jan 2022',
        endDate: 'Dec 2024',
        description: 'Built APIs',
        fingerprint: 'fp-exp-9',
      );
      Experience? saved;

      await tester.pumpWidget(
        _wrapApp(
          Builder(
            builder: (context) => ElevatedButton(
              onPressed: () async {
                saved = await ExperienceBottomSheet.show(
                  context,
                  existing: existing,
                );
              },
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      // Clear endDate using the clear suffix button
      final clearBtn = find.byIcon(Icons.close_rounded);
      expect(clearBtn, findsOneWidget);
      await tester.ensureVisible(clearBtn);
      await tester.tap(clearBtn);
      await tester.pump();

      final saveBtn = find.byType(ElevatedButton).last;
      await tester.ensureVisible(saveBtn);
      await tester.tap(saveBtn);
      await tester.pumpAndSettle();

      expect(saved, isNotNull);
      expect(saved!.endDate, isNull);
      expect(saved!.fingerprint, 'fp-exp-9');
    });

    test('RemoteJobDataSource & RemoteTemplateDataSource throw ApiException on non-200', () async {
      final client = MockClient((_) async => http.Response('{"error":"bad"}', 429));
      final jobDs = RemoteJobDataSource(httpClient: client);
      final tplDs = RemoteTemplateDataSource(httpClient: client);

      expect(
        () => jobDs.extractFromText('hello'),
        throwsA(isA<ApiException>().having((e) => e.statusCode, 'statusCode', 429)),
      );
      expect(
        () => tplDs.getAllTemplates(),
        throwsA(isA<ApiException>().having((e) => e.statusCode, 'statusCode', 429)),
      );
    });

    test('RemoteLibraryDataSource drains 200 response stream on write requests', () async {
      final client = _TrackingByteStreamClient();
      final ds = RemoteLibraryDataSource(httpClient: client);
      await ds.deleteDraft('d1');
      expect(client.drained, isTrue);
    });

    testWidgets('Workspace PDF row confirms before deleting', (tester) async {
      final cv = CompletedCV(
        id: 'cv-1',
        jobTitle: 'Platform Engineer',
        templateId: 'ats',
        pdfPath: '/tmp/nonexistent.pdf',
        generatedAt: DateTime(2026, 1, 1),
      );

      await tester.pumpWidget(
        _wrapApp(
          Center(
            child: SizedBox(width: 360, child: WorkspacePdfRow(pdf: cv)),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));

      final l10n = AppLocalizations.of(
        tester.element(find.byType(WorkspacePdfRow)),
      )!;

      await tester.longPress(find.byType(WorkspacePdfRow));
      await tester.pumpAndSettle();
      expect(find.text(l10n.delete), findsOneWidget);
      await tester.tap(
        find.byTooltip(
          MaterialLocalizations.of(
            tester.element(find.byType(WorkspacePdfRow)),
          ).closeButtonTooltip,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.more_horiz));
      await tester.pumpAndSettle();

      await tester.tap(find.text(l10n.delete));
      await tester.pumpAndSettle();

      expect(find.byType(CleverConfirmSheet), findsOneWidget);
    });

    testWidgets('CleverHeaderStep hydrates controllers when draft arrives asynchronously', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({
        'onboarding_form_draft': jsonEncode(
          OnboardingState(
            currentPage: 0,
            formData: const UserProfile(
              fullName: 'Restored User',
              email: 'restored@test.com',
            ),
          ).toJson(),
        ),
      });

      await tester.pumpWidget(
        _wrapApp(
          SizedBox(
            height: 600,
            child: CleverHeaderStep(onNext: () {}),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Restored User'), findsOneWidget);
      expect(find.text('restored@test.com'), findsOneWidget);
    });

    testWidgets('CleverMethodChoiceStep renders back button and calls onBack', (
      tester,
    ) async {
      var backCalls = 0;
      await tester.pumpWidget(
        _wrapApp(
          SizedBox(
            height: 600,
            child: CleverMethodChoiceStep(
              onManualEntry: () {},
              onImportSuccess: (_) {},
              onBack: () => backCalls++,
            ),
          ),
        ),
      );
      await tester.pump();

      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pump();
      expect(backCalls, 1);
    });

    testWidgets('FloatingActionCircle lets background taps through when closed and dismisses on outside tap when open', (
      tester,
    ) async {
      var bgTaps = 0;
      await tester.pumpWidget(
        _wrapApp(
          Stack(
            fit: StackFit.expand,
            children: [
              Positioned(
                top: 40,
                left: 20,
                child: ElevatedButton(
                  onPressed: () => bgTaps++,
                  child: const Text('bg'),
                ),
              ),
              Positioned.fill(
                child: FloatingActionCircle(navigationShell: _NoopNavShell()),
              ),
            ],
          ),
        ),
      );
      await tester.pump();

      await tester.tap(find.text('bg'));
      expect(bgTaps, 1);

      // Open FAB menu via bottom-right toggle
      await tester.tap(
        find
            .descendant(
              of: find.byType(FloatingActionCircle),
              matching: find.byType(GestureDetector),
            )
            .last,
      );
      await tester.pump(const Duration(milliseconds: 450));

      // Tapping top-left should dismiss menu without incrementing bgTaps
      await tester.tapAt(const Offset(10, 10));
      await tester.pump(const Duration(milliseconds: 450));
      expect(bgTaps, 1);
    });
  });
}
