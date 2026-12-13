import 'dart:convert';

import 'package:clever/data/datasources/remote_cv_datasource.dart';
import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:clever/l10n/generated/app_localizations_en.dart';
import 'package:clever/l10n/generated/app_localizations_id.dart';
import 'package:clever/presentation/common/widgets/clever/clever_import_loading_screen.dart';
import 'package:clever/presentation/common/widgets/clever/clever_loading_screen.dart';
import 'package:clever/presentation/common/widgets/clever/clever_lottery_text.dart';
import 'package:clever/presentation/common/widgets/clever/clever_mascot.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_micro_interactions/flutter_micro_interactions.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    dotenv.testLoad(fileInput: 'BASE_URL=https://api.test/api');
  });

  testWidgets(
    'CleverLoadingScreen uses Apple spinner and lottery text spin animation',
    (WidgetTester tester) async {
      final semantics = tester.ensureSemantics();

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const CleverLoadingScreen(
            messages: ['membaca dokumen', 'mengekstrak teks'],
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(CupertinoActivityIndicator), findsOneWidget);
      expect(find.byType(CleverLotteryText), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.byType(TypewriterText), findsNothing);
      expect(find.bySemanticsLabel('membaca dokumen'), findsOneWidget);

      // Advance past displayDuration (1900ms) + spinDuration (560ms).
      await tester.pump(const Duration(milliseconds: 1950));
      await tester.pump(const Duration(milliseconds: 600));

      expect(find.bySemanticsLabel('mengekstrak teks'), findsOneWidget);

      semantics.dispose();
    },
  );

  for (final config in [
    (name: '402x874 notched phone', size: const Size(402, 874), topPad: 48.0),
    (name: '360x640 compact phone', size: const Size(360, 640), topPad: 24.0),
  ]) {
    testWidgets(
      'header and Apple spinner stay clear above mascot on ${config.name}',
      (WidgetTester tester) async {
        tester.view.physicalSize = config.size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          MediaQuery(
            data: MediaQueryData(
              size: config.size,
              padding: EdgeInsets.only(top: config.topPad, bottom: 20),
            ),
            child: MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const CleverLoadingScreen(
                messages: ['membaca syarat lowongan'],
              ),
            ),
          ),
        );
        await tester.pump();

        final textRect = tester.getRect(find.byType(CleverLotteryText));
        final spinnerRect = tester.getRect(
          find.byType(CupertinoActivityIndicator),
        );
        final mascotRect = tester.getRect(find.byType(CleverMascot));

        expect(textRect.bottom, lessThan(spinnerRect.top));
        expect(spinnerRect.bottom, lessThan(mascotRect.top - 24));
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('CleverLoadingScreen hides batal when uncancellable', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const CleverLoadingScreen(
          messages: ['memproses data'],
          showBatal: false,
        ),
      ),
    );
    await tester.pump();

    expect(find.text('batal'), findsNothing);
    expect(find.text('cancel'), findsNothing);
  });

  testWidgets(
    'import loading covers tab navigation and only dismisses its own route',
    (tester) async {
      final rootNavigator = GlobalKey<NavigatorState>();
      late VoidCallback finishImport;
      const tabs = Key('app tabs');
      const startCv = Key('start CV import');
      const startKhs = Key('start KHS import');

      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: rootNavigator,
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
          bottomNavigationBar: TextButton(
            key: tabs,
            onPressed: () {},
            child: const Text('Bottom navigation'),
          ),
            body: Navigator(
              onGenerateRoute: (_) => MaterialPageRoute<void>(
                builder: (context) => Column(
                  children: [
                    TextButton(
                      key: startCv,
                      onPressed: () => finishImport =
                          CleverImportLoadingScreen.show(context),
                      child: const Text('CV import'),
                    ),
                    TextButton(
                      key: startKhs,
                      onPressed: () =>
                          finishImport = CleverImportLoadingScreen.show(
                            context,
                            messages: [
                              AppLocalizations.of(context)!.importKhsScanning,
                            ],
                          ),
                      child: const Text('KHS import'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

      Future<void> finishTransition() async {
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 600));
        await tester.pump();
      }

      await tester.tap(find.byKey(startCv));
      await finishTransition();
      expect(find.byType(CleverImportLoadingScreen), findsOneWidget);
      expect(find.byKey(tabs).hitTestable(), findsNothing);

      await tester.tap(find.text('cancel'));
      await finishTransition();
      expect(find.byKey(tabs).hitTestable(), findsOneWidget);

      rootNavigator.currentState!.push(
        MaterialPageRoute<void>(
          builder: (_) => const Scaffold(body: Text('Next screen')),
        ),
      );
      finishImport();
      await finishTransition();
      expect(find.text('Next screen'), findsOneWidget);
      rootNavigator.currentState!.pop();
      await finishTransition();

      await tester.tap(find.byKey(startKhs));
      await finishTransition();
      expect(find.byKey(tabs).hitTestable(), findsNothing);
      expect(find.text(AppLocalizationsEn().importKhsScanning), findsOneWidget);
      finishImport();
      await finishTransition();
      expect(find.byKey(tabs).hitTestable(), findsOneWidget);
    },
  );

  test('every rotating loading string in EN and ID is at most 4 words', () {
    final l10nVariants = <AppLocalizations>[
      AppLocalizationsEn(),
      AppLocalizationsId(),
    ];

    for (final l10n in l10nVariants) {
      final phrases = [
        // CV tailoring (9)
        l10n.aiTailoringResearchingCompany,
        l10n.aiTailoringReadingRequirements,
        l10n.aiTailoringCheckingCareerBank,
        l10n.aiTailoringAnalyzingMatch,
        l10n.aiTailoringPickingRelevantHistory,
        l10n.aiTailoringMatchingKeywords,
        l10n.aiTailoringStudyingJobdesk,
        l10n.aiTailoringRewritingDescriptions,
        l10n.aiTailoringCheckingRecruiter,
        // OCR job scan (5)
        l10n.ocrReadingDocument,
        l10n.ocrExtractingText,
        l10n.ocrReadingVacancy,
        l10n.ocrFilteringRequirements,
        l10n.ocrOrganizingData,
        // Template gallery (3)
        l10n.fetchingTemplates,
        l10n.preparingGallery,
        l10n.loadingPreview,
        // PDF generation (5)
        l10n.processingData,
        l10n.applyingDesign,
        l10n.creatingPages,
        l10n.pdfVerifyingAts,
        l10n.finalizingPdf,
        // CV import (4)
        l10n.importCvReading,
        l10n.importCvExtractingHistory,
        l10n.importCvDetectingSkills,
        l10n.importCvFillingBank,
        // KHS academic import (4)
        l10n.importKhsScanning,
        l10n.importKhsReadingCourses,
        l10n.importKhsExtractingGrades,
        l10n.importKhsOrganizing,
        // Auth loading (3)
        l10n.authLoadingVerifying,
        l10n.authLoadingSyncingBank,
        l10n.authLoadingPreparing,
      ];

      for (final phrase in phrases) {
        final wordCount = phrase.trim().split(RegExp(r'\s+')).length;
        expect(
          wordCount,
          lessThanOrEqualTo(4),
          reason: '"$phrase" ($wordCount words) exceeds 4 words',
        );
      }
    }
  });

  testWidgets(
    'CleverLoadingScreen spins cleanly on liveMessage stage updates',
    (WidgetTester tester) async {
      final semantics = tester.ensureSemantics();
      final stage = ValueNotifier<String>('sedang meriset perusahaan');
      addTearDown(stage.dispose);

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: CleverLoadingScreen(liveMessage: stage),
        ),
      );
      await tester.pump();
      expect(
        find.bySemanticsLabel('sedang meriset perusahaan'),
        findsOneWidget,
      );

      // Push past the 700ms hold window, update stage, and finish 560ms spin.
      await tester.pump(const Duration(milliseconds: 750));
      stage.value = 'menyesuaikan keyword ATS';
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));

      expect(
        find.bySemanticsLabel('menyesuaikan keyword ATS'),
        findsOneWidget,
      );
      semantics.dispose();
    },
  );

  test(
    'RemoteCVDataSource.tailorProfile parses SSE stages and JSON fallback',
    () async {
      final sseClient = MockClient.streaming((request, bodyStream) async {
        expect(request.headers['accept'], 'text/event-stream');
        final chunks = [
          'event: stage\ndata: {"stage":"researching_company"}\n\n',
          'event: stage\ndata: {"stage":"writing_summary"}\n\n',
          'event: done\ndata: {"tailoredProfile":{},"summary":"Ready"}\n\n',
        ].map(utf8.encode);
        return http.StreamedResponse(
          Stream.fromIterable(chunks),
          200,
          headers: {'content-type': 'text/event-stream; charset=utf-8'},
        );
      });

      final sseDataSource = RemoteCVDataSource(httpClient: sseClient);
      final stages = <String>[];
      final sseResult = await sseDataSource.tailorProfile(
        masterProfileJson: {'fullName': 'Budi'},
        jobInputJson: {'jobTitle': 'Engineer'},
        onStage: stages.add,
      );
      expect(stages, ['researching_company', 'writing_summary']);
      expect(sseResult['summary'], 'Ready');

      final jsonFallbackClient = MockClient.streaming((request, bodyStream) async {
        return http.StreamedResponse(
          Stream.value(utf8.encode('{"tailoredProfile":{},"summary":"Plain"}')),
          200,
          headers: {'content-type': 'application/json'},
        );
      });
      final jsonDataSource = RemoteCVDataSource(httpClient: jsonFallbackClient);
      final jsonStages = <String>[];
      final jsonResult = await jsonDataSource.tailorProfile(
        masterProfileJson: {'fullName': 'Budi'},
        jobInputJson: {'jobTitle': 'Engineer'},
        onStage: jsonStages.add,
      );
      expect(jsonStages, isEmpty);
      expect(jsonResult['summary'], 'Plain');
    },
  );
}
