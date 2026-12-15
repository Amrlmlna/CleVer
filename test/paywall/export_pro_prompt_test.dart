import 'dart:async';
import 'dart:typed_data';

import 'package:clever/core/services/ad_service.dart';
import 'package:clever/core/services/analytics_service.dart';
import 'package:clever/core/utils/custom_snackbar.dart';
import 'package:clever/data/datasources/remote_cv_datasource.dart';
import 'package:clever/data/utils/data_error_mapper.dart';
import 'package:clever/domain/entities/completed_cv.dart';
import 'package:clever/domain/entities/cv_data.dart';
import 'package:clever/domain/entities/cv_template.dart';
import 'package:clever/domain/entities/job_input.dart';
import 'package:clever/domain/entities/pdf_generation_result.dart';
import 'package:clever/domain/entities/subject.dart';
import 'package:clever/domain/entities/tailored_cv_result.dart';
import 'package:clever/domain/entities/tailoring_options.dart';
import 'package:clever/domain/entities/user_profile.dart';
import 'package:clever/domain/repositories/cv_repository.dart';
import 'package:clever/domain/repositories/draft_repository.dart';
import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:clever/presentation/auth/providers/auth_state_provider.dart';
import 'package:clever/presentation/cv/providers/cv_download_provider.dart';
import 'package:clever/presentation/cv/providers/cv_generation_provider.dart';
import 'package:clever/presentation/drafts/pages/drafts_page.dart';
import 'package:clever/presentation/drafts/providers/application_library_provider.dart';
import 'package:clever/presentation/drafts/providers/completed_cv_provider.dart';
import 'package:clever/presentation/drafts/providers/draft_provider.dart';
import 'package:clever/presentation/home/pages/home_page.dart';
import 'package:clever/presentation/home/providers/paywall_provider.dart';
import 'package:clever/presentation/paywall/models/paywall_models.dart';
import 'package:clever/presentation/paywall/widgets/export_pro_prompt_dialog.dart';
import 'package:clever/presentation/templates/pages/template_preview_page.dart';
import 'package:clever/presentation/templates/providers/template_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeAnalyticsService implements AnalyticsService {
  final List<(String event, Map<String, Object?> props)> recorded = [];

  @override
  Future<void> trackExportProPromptShown({
    required String state,
    required String surface,
    int? remainingCount,
  }) async {
    recorded.add((
      'export_pro_prompt_shown',
      {'state': state, 'surface': surface, 'remaining_count': remainingCount},
    ));
  }

  @override
  Future<void> trackExportProPromptCtaTapped({
    required String state,
    required String surface,
    int? remainingCount,
  }) async {
    recorded.add((
      'export_pro_prompt_cta_tapped',
      {'state': state, 'surface': surface, 'remaining_count': remainingCount},
    ));
  }

  @override
  Future<void> trackExportProPromptDismissed({
    required String state,
    required String surface,
    int? remainingCount,
  }) async {
    recorded.add((
      'export_pro_prompt_dismissed',
      {'state': state, 'surface': surface, 'remaining_count': remainingCount},
    ));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => Future<void>.value();
}

class _FakeAdService extends AdService {
  final bool allowExport;
  int calls = 0;

  _FakeAdService({this.allowExport = true});

  @override
  Future<bool> showForExport(
    BuildContext context, {
    required String attemptId,
  }) async {
    calls++;
    return allowExport;
  }
}

class _FakeCVRepository implements CVRepository {
  final Future<PDFGenerationResult> Function(int attempt)? onDownload;
  int downloadCalls = 0;

  _FakeCVRepository({this.onDownload});

  @override
  Future<PDFGenerationResult> downloadPDF({
    required CVData cvData,
    required String templateId,
    String? locale,
    bool usePhoto = false,
    String? photoUrl,
  }) {
    downloadCalls++;
    return onDownload!(downloadCalls);
  }

  @override
  Future<TailoredCVResult> tailorProfile({
    required UserProfile masterProfile,
    required JobInput jobInput,
    String? locale,
    TailoringOptions? options,
    void Function(String stage)? onStage,
  }) => throw UnimplementedError();

  @override
  Future<String> rewriteContent(
    String originalText, {
    String? locale,
    String? instruction,
  }) async => originalText;

  @override
  Future<({List<Subject> subjects, String? gpa})> parseStudyCard(
    String text,
  ) async => (subjects: const <Subject>[], gpa: null);
}

class _InMemoryDraftRepository implements DraftRepository {
  final List<CVData> saved = [];

  @override
  Future<void> saveDraft(CVData cv) async {
    saved.removeWhere((d) => d.id == cv.id);
    saved.add(cv);
  }

  @override
  Future<void> saveAllDrafts(List<CVData> drafts) async {
    saved
      ..clear()
      ..addAll(drafts);
  }

  @override
  Future<List<CVData>> getDrafts() async => List<CVData>.unmodifiable(saved);

  @override
  Future<void> deleteDraft(String id) async {
    saved.removeWhere((d) => d.id == id);
  }
}

class _FakeCompletedCVNotifier extends CompletedCVNotifier {
  @override
  Future<List<CompletedCV>> build() async => const [];
}

class _FakeApplicationLibraryNotifier extends ApplicationLibraryNotifier {
  @override
  Future<ApplicationLibrary> build() async => const ApplicationLibrary([], []);

  @override
  Future<void> refresh() async {}
}

const _testProfile = UserProfile(fullName: 'Budi Santoso', email: 'b@test.com');

Widget _buildRouterApp({
  required ProviderContainer container,
  required Widget home,
  Locale locale = const Locale('id'),
}) {
  final router = GoRouter(
    routes: [GoRoute(path: '/', builder: (_, _) => home)],
  );

  return UncontrolledProviderScope(
    container: container,
    child: MaterialApp.router(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: router,
    ),
  );
}

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await dotenv.load(fileName: '.env');
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Model parsing', () {
    test('CVTemplate parses deviceLimitReached and isDeviceBlocked', () {
      final freeBlocked = CVTemplate.fromJson({
        'id': 'ats',
        'name': 'ATS',
        'description': 'Clean',
        'thumbnailUrl': '',
        'isSubscribed': false,
        'deviceLimitReached': true,
      });
      expect(freeBlocked.deviceLimitReached, isTrue);
      expect(freeBlocked.isDeviceBlocked, isTrue);

      final paidUser = freeBlocked.copyWith(isSubscribed: true);
      expect(paidUser.isDeviceBlocked, isFalse);

      final defaultTemplate = CVTemplate.fromJson({
        'id': 'ats',
        'name': 'ATS',
        'description': 'Clean',
        'thumbnailUrl': '',
      });
      expect(defaultTemplate.deviceLimitReached, isFalse);
      expect(defaultTemplate.isDeviceBlocked, isFalse);
    });

    test('PDFGenerationResult defaults fromCache to false', () {
      final fresh = PDFGenerationResult(
        bytes: Uint8List(0),
        pdfUrl: 'https://example.com/cv.pdf',
      );
      final cached = PDFGenerationResult(
        bytes: Uint8List(0),
        pdfUrl: 'https://example.com/cv.pdf',
        fromCache: true,
      );
      expect(fresh.fromCache, isFalse);
      expect(cached.fromCache, isTrue);
    });

    test('RemoteCVDataSource.downloadPDF parses fromCache flag from backend response', () async {
      dotenv.testLoad(fileInput: 'BASE_URL=https://api.test/api');
      final client = MockClient((request) async {
        if (request.url.path.endsWith('/generate')) {
          return http.Response(
            '{"pdfUrl":"https://cdn.test/cv.pdf","remotePath":"pdfs/u/cv.pdf","fromCache":true}',
            200,
          );
        }
        return http.Response.bytes(Uint8List.fromList('%PDF-1.4\n'.codeUnits), 200);
      });

      final result = await http.runWithClient(
        () => RemoteCVDataSource(httpClient: client).downloadPDF(
          cvDataJson: const {'summary': 'test'},
          templateId: 'ats',
        ),
        () => client,
      );

      expect(result.fromCache, isTrue);
      expect(result.remotePath, 'pdfs/u/cv.pdf');
    });
  });

  group('ExportProPromptDialog UI & interactions', () {
    Widget wrapPrompt(
      Widget child, {
      Locale locale = const Locale('id'),
      bool disableAnimations = false,
    }) {
      return MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, widget) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            disableAnimations: disableAnimations,
          ),
          child: widget!,
        ),
        home: Scaffold(body: child),
      );
    }

    for (final viewport in [const Size(360, 640), const Size(402, 874)]) {
      testWidgets(
        'renders all 3 states cleanly with no overflow at ${viewport.width.toInt()}x${viewport.height.toInt()}',
        (tester) async {
          tester.view.physicalSize = viewport;
          tester.view.devicePixelRatio = 1.0;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);

          await tester.pumpWidget(
            wrapPrompt(
              const ExportProPromptDialog(
                state: ExportPromptState.remaining(1),
                passSlot: Text('promo slot'),
              ),
            ),
          );
          await tester.pump();
          expect(find.text('Pro'), findsOneWidget);
          expect(find.text('kuota ekspor'), findsOneWidget);
          expect(find.text('kredit kamu tinggal 1'), findsOneWidget);
          expect(find.text('promo slot'), findsOneWidget);
          expect(find.text('lihat paket Pro'), findsOneWidget);
          expect(tester.takeException(), isNull);

          await tester.pumpWidget(
            wrapPrompt(
              const ExportProPromptDialog(state: ExportPromptState.exhausted()),
            ),
          );
          await tester.pump();
          expect(find.text('kuota ekspor'), findsOneWidget);
          expect(find.text('ekspor gratismu habis'), findsOneWidget);
          expect(tester.takeException(), isNull);

          await tester.pumpWidget(
            wrapPrompt(
              const ExportProPromptDialog(
                state: ExportPromptState.deviceLimit(),
              ),
            ),
          );
          await tester.pump();
          expect(find.text('kuota perangkat'), findsOneWidget);
          expect(find.text('batas perangkat tercapai'), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );
    }

    testWidgets('renders English copy and dynamic remaining count', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrapPrompt(
          const ExportProPromptDialog(state: ExportPromptState.remaining(2)),
          locale: const Locale('en'),
        ),
      );
      await tester.pump();

      expect(find.text('export quota'), findsOneWidget);
      expect(find.text('you have 2 credits left'), findsOneWidget);
      expect(find.text('see Pro plans'), findsOneWidget);

      await tester.pumpWidget(
        wrapPrompt(
          const ExportProPromptDialog(state: ExportPromptState.remaining(1)),
          locale: const Locale('en'),
        ),
      );
      await tester.pump();
      expect(find.text('you have 1 credit left'), findsOneWidget);

      await tester.pumpWidget(
        wrapPrompt(
          const ExportProPromptDialog(state: ExportPromptState.deviceLimit()),
          locale: const Locale('en'),
        ),
      );
      await tester.pump();
      expect(find.text('device quota'), findsOneWidget);
      expect(find.text('device limit reached'), findsOneWidget);
    });

    testWidgets(
      'show() returns seeProPlans on CTA, dismissed on close/barrier, and respects reduceMotion',
      (tester) async {
        final analytics = _FakeAnalyticsService();
        ExportPromptAction? lastAction;

        await tester.pumpWidget(
          wrapPrompt(
            Builder(
              builder: (ctx) => Column(
                children: [
                  TextButton(
                    onPressed: () async {
                      lastAction = await ExportProPromptDialog.show(
                        ctx,
                        state: const ExportPromptState.remaining(1),
                        surface: 'home',
                        analytics: analytics,
                      );
                    },
                    child: const Text('open'),
                  ),
                ],
              ),
            ),
            disableAnimations: true,
          ),
        );

        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('export_pro_prompt_cta')));
        await tester.pumpAndSettle();
        expect(lastAction, ExportPromptAction.seeProPlans);
        expect(
          analytics.recorded.map((e) => e.$1),
          ['export_pro_prompt_shown', 'export_pro_prompt_cta_tapped'],
        );

        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('export_pro_prompt_close')));
        await tester.pumpAndSettle();
        expect(lastAction, ExportPromptAction.dismissed);

        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();
        // Tap scrim at top-left outside card.
        await tester.tapAt(const Offset(10, 10));
        await tester.pumpAndSettle();
        expect(lastAction, ExportPromptAction.dismissed);
        expect(
          analytics.recorded.where((e) => e.$1 == 'export_pro_prompt_dismissed'),
          hasLength(2),
        );
      },
    );
  });

  group('CVDownloadNotifier 402 & device limit handling', () {
    const freeTemplate = CVTemplate(
      id: 'ats',
      name: 'ATS',
      description: 'Clean ATS',
      thumbnailUrl: '',
      isSubscribed: false,
      currentUsage: 1,
      maxFreeGenerations: 2,
    );

    const subscribedTemplate = CVTemplate(
      id: 'ats',
      name: 'ATS',
      description: 'Clean ATS',
      thumbnailUrl: '',
      isSubscribed: true,
      currentUsage: 2,
      maxFreeGenerations: 2,
    );

    testWidgets(
      '402 PAYMENT_REQUIRED opens ExportProPromptDialog without warning toast, and CTA purchase auto-continues export',
      (tester) async {
        final secondAttemptCompleter = Completer<PDFGenerationResult>();
        final fakeRepo = _FakeCVRepository(
          onDownload: (attempt) {
            if (attempt == 1) {
              return Future.error(
                DataError(
                  'Limit reached',
                  code: 'PAYMENT_REQUIRED',
                  statusCode: 402,
                ),
              );
            }
            return secondAttemptCompleter.future;
          },
        );
        final draftRepo = _InMemoryDraftRepository();
        final fakeAd = _FakeAdService(allowExport: true);

        var isSubscribed = false;
        PaywallSource? capturedSource;
        var paywallCalls = 0;

        final container = ProviderContainer(
          overrides: [
            authStateProvider.overrideWith((_) => Stream.value(null)),
            adServiceProvider.overrideWithValue(fakeAd),
            cvRepositoryProvider.overrideWithValue(fakeRepo),
            draftRepositoryProvider.overrideWithValue(draftRepo),
            templatesProvider.overrideWith(
              (_) async => [isSubscribed ? subscribedTemplate : freeTemplate],
            ),
            paywallPresenterProvider.overrideWithValue((
              context, {
              required source,
              templateId,
              openSpinImmediately = false,
            }) async {
              paywallCalls++;
              capturedSource = source;
              isSubscribed = true;
              return true;
            }),
          ],
        );
        addTearDown(container.dispose);

        await container.read(templatesProvider.future);
        await container.read(draftsProvider.future);
        container
            .read(cvCreationProvider.notifier)
            .startNewCV(const JobInput(jobTitle: 'Backend Engineer'));
        container.read(cvCreationProvider.notifier).setUserProfile(_testProfile);

        late BuildContext rootContext;
        late BuildContext childContext;
        await tester.pumpWidget(
          _buildRouterApp(
            container: container,
            home: Scaffold(
              body: Builder(
                builder: (ctx) {
                  rootContext = ctx;
                  return ElevatedButton(
                    onPressed: () {
                      Navigator.of(ctx).push(
                        MaterialPageRoute<void>(
                          builder: (c) {
                            childContext = c;
                            return const Scaffold(body: Text('preview'));
                          },
                        ),
                      );
                    },
                    child: const Text('open'),
                  );
                },
              ),
            ),
          ),
        );

        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();

        final downloadFuture = container
            .read(cvDownloadProvider.notifier)
            .attemptDownload(context: childContext, styleId: 'ats');
        await tester.pump(const Duration(milliseconds: 350));
        await tester.pumpAndSettle();

        expect(find.byKey(CustomSnackBar.toastKey), findsNothing);
        expect(find.text('ekspor gratismu habis'), findsOneWidget);
        expect(paywallCalls, 0);

        // Tapping CTA opens paywall, refreshes templates, and auto-continues export.
        await tester.tap(find.byKey(const Key('export_pro_prompt_cta')));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

        expect(paywallCalls, 1);
        expect(capturedSource, PaywallSource.exportLimit402);
        expect(fakeRepo.downloadCalls, 2);
        expect(
          container.read(cvDownloadProvider).status,
          DownloadStatus.generating,
        );

        // Unmount before completing so OpenFilex/method-channels aren't touched.
        Navigator.of(rootContext).pop();
        await tester.pumpAndSettle();
        secondAttemptCompleter.completeError(Exception('done'));
        await downloadFuture;
      },
    );

    testWidgets(
      '402 DEVICE_LIMIT_REACHED opens device-limit modal, marks session flag, and skips paywall on close',
      (tester) async {
        final fakeRepo = _FakeCVRepository(
          onDownload: (_) => Future.error(
            DataError(
              'Device limit reached',
              code: 'DEVICE_LIMIT_REACHED',
              statusCode: 402,
            ),
          ),
        );
        final draftRepo = _InMemoryDraftRepository();
        final fakeAd = _FakeAdService(allowExport: true);
        var paywallCalls = 0;

        final container = ProviderContainer(
          overrides: [
            authStateProvider.overrideWith((_) => Stream.value(null)),
            adServiceProvider.overrideWithValue(fakeAd),
            cvRepositoryProvider.overrideWithValue(fakeRepo),
            draftRepositoryProvider.overrideWithValue(draftRepo),
            templatesProvider.overrideWith((_) async => [freeTemplate]),
            paywallPresenterProvider.overrideWithValue((
              context, {
              required source,
              templateId,
              openSpinImmediately = false,
            }) async {
              paywallCalls++;
              return false;
            }),
          ],
        );
        addTearDown(container.dispose);

        await container.read(templatesProvider.future);
        await container.read(draftsProvider.future);
        container
            .read(cvCreationProvider.notifier)
            .startNewCV(const JobInput(jobTitle: 'Backend Engineer'));
        container.read(cvCreationProvider.notifier).setUserProfile(_testProfile);

        late BuildContext pageContext;
        await tester.pumpWidget(
          _buildRouterApp(
            container: container,
            home: Scaffold(
              body: Builder(
                builder: (ctx) {
                  pageContext = ctx;
                  return const SizedBox.shrink();
                },
              ),
            ),
          ),
        );

        final future = container
            .read(cvDownloadProvider.notifier)
            .attemptDownload(context: pageContext, styleId: 'ats');
        await tester.pump(const Duration(milliseconds: 350));
        await tester.pumpAndSettle();

        expect(find.byKey(CustomSnackBar.toastKey), findsNothing);
        expect(find.text('kuota perangkat'), findsOneWidget);
        expect(find.text('batas perangkat tercapai'), findsOneWidget);
        expect(container.read(deviceLimitReachedProvider), isTrue);

        await tester.tap(find.byKey(const Key('export_pro_prompt_close')));
        await tester.pumpAndSettle();
        await future;

        expect(paywallCalls, 0);
      },
    );

    testWidgets(
      'pre-detected deviceLimitReached template skips rewarded ad and shows device-limit modal directly',
      (tester) async {
        const preBlockedTemplate = CVTemplate(
          id: 'ats',
          name: 'ATS',
          description: 'Clean ATS',
          thumbnailUrl: '',
          isSubscribed: false,
          currentUsage: 0,
          maxFreeGenerations: 2,
          deviceLimitReached: true,
        );
        final fakeRepo = _FakeCVRepository();
        final draftRepo = _InMemoryDraftRepository();
        final fakeAd = _FakeAdService(allowExport: true);

        final container = ProviderContainer(
          overrides: [
            authStateProvider.overrideWith((_) => Stream.value(null)),
            adServiceProvider.overrideWithValue(fakeAd),
            cvRepositoryProvider.overrideWithValue(fakeRepo),
            draftRepositoryProvider.overrideWithValue(draftRepo),
            templatesProvider.overrideWith((_) async => [preBlockedTemplate]),
          ],
        );
        addTearDown(container.dispose);

        await container.read(templatesProvider.future);
        await container.read(draftsProvider.future);
        container
            .read(cvCreationProvider.notifier)
            .startNewCV(const JobInput(jobTitle: 'Backend Engineer'));
        container.read(cvCreationProvider.notifier).setUserProfile(_testProfile);

        late BuildContext pageContext;
        await tester.pumpWidget(
          _buildRouterApp(
            container: container,
            home: Scaffold(
              body: Builder(
                builder: (ctx) {
                  pageContext = ctx;
                  return const SizedBox.shrink();
                },
              ),
            ),
          ),
        );

        final future = container
            .read(cvDownloadProvider.notifier)
            .attemptDownload(context: pageContext, styleId: 'ats');
        await tester.pumpAndSettle();

        expect(fakeAd.calls, 0);
        expect(fakeRepo.downloadCalls, 0);
        expect(find.text('batas perangkat tercapai'), findsOneWidget);

        await tester.tap(find.byKey(const Key('export_pro_prompt_close')));
        await tester.pumpAndSettle();
        await future;
      },
    );
  });

  group('TemplatePreviewPage swipe-bar sub-labels', () {
    Future<void> pumpPreviewWithTemplate(
      WidgetTester tester,
      CVTemplate template, {
      bool sessionDeviceBlocked = false,
    }) async {
      final container = ProviderContainer(
        overrides: [
          authStateProvider.overrideWith((_) => Stream.value(null)),
          templatesProvider.overrideWith((_) async => [template]),
        ],
      );
      addTearDown(container.dispose);
      if (sessionDeviceBlocked) {
        container.read(deviceLimitReachedProvider.notifier).markReached();
      }

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            locale: Locale('id'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: TemplatePreviewPage(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
    }

    testWidgets('shows sisa 1 ekspor gratis when 1 free export remains', (
      tester,
    ) async {
      await pumpPreviewWithTemplate(
        tester,
        const CVTemplate(
          id: 'ats',
          name: 'ATS',
          description: 'Clean ATS',
          thumbnailUrl: '',
          currentUsage: 1,
          maxFreeGenerations: 2,
          isSubscribed: false,
        ),
      );
      expect(find.text('sisa 1 ekspor gratis'), findsOneWidget);
    });

    testWidgets('shows sisa 0 ekspor gratis when free quota is exhausted', (
      tester,
    ) async {
      await pumpPreviewWithTemplate(
        tester,
        const CVTemplate(
          id: 'ats',
          name: 'ATS',
          description: 'Clean ATS',
          thumbnailUrl: '',
          currentUsage: 2,
          maxFreeGenerations: 2,
          isSubscribed: false,
        ),
      );
      expect(find.text('sisa 0 ekspor gratis'), findsOneWidget);
    });

    testWidgets(
      'shows kuota perangkat habis when template.deviceLimitReached is true',
      (tester) async {
        await pumpPreviewWithTemplate(
          tester,
          const CVTemplate(
            id: 'ats',
            name: 'ATS',
            description: 'Clean ATS',
            thumbnailUrl: '',
            currentUsage: 0,
            maxFreeGenerations: 2,
            isSubscribed: false,
            deviceLimitReached: true,
          ),
        );
        expect(find.text('kuota perangkat habis'), findsOneWidget);
      },
    );

    testWidgets(
      'shows kuota perangkat habis when session deviceLimitReachedProvider is true',
      (tester) async {
        await pumpPreviewWithTemplate(
          tester,
          const CVTemplate(
            id: 'ats',
            name: 'ATS',
            description: 'Clean ATS',
            thumbnailUrl: '',
            currentUsage: 0,
            maxFreeGenerations: 2,
            isSubscribed: false,
          ),
          sessionDeviceBlocked: true,
        );
        expect(find.text('kuota perangkat habis'), findsOneWidget);
      },
    );

    testWidgets('shows job hunter pass for Pro subscribers', (tester) async {
      await pumpPreviewWithTemplate(
        tester,
        const CVTemplate(
          id: 'ats',
          name: 'ATS',
          description: 'Clean ATS',
          thumbnailUrl: '',
          currentUsage: 2,
          maxFreeGenerations: 2,
          isSubscribed: true,
        ),
      );
      expect(find.text('job hunter pass'), findsOneWidget);
    });
  });

  group('HomePage & DraftFolderPage queued prompt consumption', () {
    testWidgets(
      'HomePage consumes queued ExportPromptState.remaining(1) and routes CTA into PaywallSource.postExport',
      (tester) async {
        PaywallSource? capturedSource;
        var paywallCalls = 0;

        final container = ProviderContainer(
          overrides: [
            authStateProvider.overrideWith((_) => Stream.value(null)),
            completedCVProvider.overrideWith(_FakeCompletedCVNotifier.new),
            draftRepositoryProvider.overrideWithValue(
              _InMemoryDraftRepository(),
            ),
            paywallPresenterProvider.overrideWithValue((
              context, {
              required source,
              templateId,
              openSpinImmediately = false,
            }) async {
              paywallCalls++;
              capturedSource = source;
              return false;
            }),
          ],
        );
        addTearDown(container.dispose);

        container.read(pendingExportPromptProvider.notifier).state =
            const ExportPromptState.remaining(1);

        await tester.pumpWidget(
          _buildRouterApp(
            container: container,
            home: const HomePage(),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));

        expect(find.text('kredit kamu tinggal 1'), findsOneWidget);
        expect(container.read(pendingExportPromptProvider), isNull);
        expect(paywallCalls, 0);

        await tester.tap(find.byKey(const Key('export_pro_prompt_cta')));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));

        expect(paywallCalls, 1);
        expect(capturedSource, PaywallSource.postExport);
      },
    );

    testWidgets(
      'DraftFolderPage consumes queued ExportPromptState.exhausted() on return',
      (tester) async {
        PaywallSource? capturedSource;
        var paywallCalls = 0;

        final container = ProviderContainer(
          overrides: [
            authStateProvider.overrideWith((_) => Stream.value(null)),
            completedCVProvider.overrideWith(_FakeCompletedCVNotifier.new),
            draftRepositoryProvider.overrideWithValue(
              _InMemoryDraftRepository(),
            ),
            applicationLibraryProvider.overrideWith(
              _FakeApplicationLibraryNotifier.new,
            ),
            paywallPresenterProvider.overrideWithValue((
              context, {
              required source,
              templateId,
              openSpinImmediately = false,
            }) async {
              paywallCalls++;
              capturedSource = source;
              return false;
            }),
          ],
        );
        addTearDown(container.dispose);

        container.read(pendingExportPromptProvider.notifier).state =
            const ExportPromptState.exhausted();

        await tester.pumpWidget(
          _buildRouterApp(
            container: container,
            home: const DraftFolderPage(folderKey: 'missing_folder'),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));

        expect(find.text('ekspor gratismu habis'), findsOneWidget);
        expect(container.read(pendingExportPromptProvider), isNull);
        expect(paywallCalls, 0);

        await tester.tap(find.byKey(const Key('export_pro_prompt_cta')));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));

        expect(paywallCalls, 1);
        expect(capturedSource, PaywallSource.postExport);
      },
    );

    testWidgets(
      'HomePage does NOT steal pendingExportPromptProvider while a root route is pushed above it',
      (tester) async {
        final rootNavKey = GlobalKey<NavigatorState>();
        final container = ProviderContainer(
          overrides: [
            authStateProvider.overrideWith((_) => Stream.value(null)),
            completedCVProvider.overrideWith(_FakeCompletedCVNotifier.new),
            draftRepositoryProvider.overrideWithValue(
              _InMemoryDraftRepository(),
            ),
            paywallPresenterProvider.overrideWithValue((
              context, {
              required source,
              templateId,
              openSpinImmediately = false,
            }) async => false),
          ],
        );
        addTearDown(container.dispose);

        final router = GoRouter(
          navigatorKey: rootNavKey,
          initialLocation: '/home',
          routes: [
            StatefulShellRoute.indexedStack(
              builder: (context, state, shell) => Scaffold(body: shell),
              branches: [
                StatefulShellBranch(
                  routes: [
                    GoRoute(
                      path: '/home',
                      builder: (context, state) => const HomePage(),
                    ),
                  ],
                ),
              ],
            ),
            GoRoute(
              path: '/preview',
              parentNavigatorKey: rootNavKey,
              builder: (context, state) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () {
                      context.go('/home');
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        container
                            .read(pendingExportPromptProvider.notifier)
                            .state = const ExportPromptState.remaining(1);
                      });
                    },
                    child: const Text('finish_export'),
                  ),
                ),
              ),
            ),
          ],
        );

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp.router(
              locale: const Locale('id'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              routerConfig: router,
            ),
          ),
        );
        await tester.pump();

        // Push root-navigator route above the shell (like TemplatePreviewPage).
        router.push('/preview');
        await tester.pumpAndSettle();

        // Even if pendingExportPromptProvider changes while /preview is on top,
        // HomePage underneath must NOT consume/steal it prematurely.
        container.read(pendingExportPromptProvider.notifier).state =
            const ExportPromptState.remaining(1);
        await tester.pump();
        expect(find.text('kredit kamu tinggal 1'), findsNothing);
        expect(
          container.read(pendingExportPromptProvider),
          const ExportPromptState.remaining(1),
        );

        // Returning to /home consumes and displays the dialog visibly.
        container.read(pendingExportPromptProvider.notifier).state = null;
        await tester.tap(find.text('finish_export'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));

        expect(find.text('kredit kamu tinggal 1'), findsOneWidget);
        expect(container.read(pendingExportPromptProvider), isNull);
      },
    );
  });
}
