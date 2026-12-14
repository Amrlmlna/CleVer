import 'dart:async';
import 'dart:typed_data';

import 'package:clever/core/services/ad_service.dart';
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
import 'package:clever/presentation/cv/providers/job_input_controller.dart';
import 'package:clever/presentation/drafts/providers/draft_provider.dart';
import 'package:clever/presentation/profile/providers/master_profile_provider.dart';
import 'package:clever/presentation/templates/providers/template_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeCVRepository implements CVRepository {
  Completer<PDFGenerationResult>? pdfCompleter;
  final List<Completer<TailoredCVResult>> tailorCompleters = [];
  int _tailorCallIndex = 0;
  int downloadCalls = 0;

  @override
  Future<PDFGenerationResult> downloadPDF({
    required CVData cvData,
    required String templateId,
    String? locale,
    bool usePhoto = false,
    String? photoUrl,
  }) {
    downloadCalls++;
    return pdfCompleter!.future;
  }

  @override
  Future<TailoredCVResult> tailorProfile({
    required UserProfile masterProfile,
    required JobInput jobInput,
    String? locale,
    TailoringOptions? options,
    void Function(String stage)? onStage,
  }) {
    final completer = tailorCompleters[_tailorCallIndex++];
    return completer.future;
  }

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

const _testProfile = UserProfile(fullName: 'Budi Santoso', email: 'b@test.com');

const _subscribedTemplate = CVTemplate(
  id: 'ats',
  name: 'ATS',
  description: 'Clean ATS',
  thumbnailUrl: 'https://example.com/ats.png',
  isSubscribed: true,
);

Widget _buildRouterApp({
  required ProviderContainer container,
  required Widget home,
}) {
  final router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (_, _) => home),
      GoRoute(
        path: '/create/user-data',
        builder: (_, _) => const Scaffold(body: Text('user-data')),
      ),
    ],
  );

  return UncontrolledProviderScope(
    container: container,
    child: MaterialApp.router(
      locale: const Locale('en'),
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

  group('Critical #5: CVDownloadNotifier unmount reset', () {
    testWidgets(
      'unmounting context mid-export resets cvDownloadProvider from generating to idle on resolve',
      (tester) async {
        final fakeRepo = _FakeCVRepository()
          ..pdfCompleter = Completer<PDFGenerationResult>();
        final draftRepo = _InMemoryDraftRepository();

        final container = ProviderContainer(
          overrides: [
            authStateProvider.overrideWith((ref) => Stream.value(null)),
            cvRepositoryProvider.overrideWithValue(fakeRepo),
            draftRepositoryProvider.overrideWithValue(draftRepo),
            templatesProvider.overrideWith((ref) async => [_subscribedTemplate]),
          ],
        );
        addTearDown(container.dispose);

        await container.read(templatesProvider.future);
        await container.read(draftsProvider.future);
        container
            .read(cvCreationProvider.notifier)
            .startNewCV(const JobInput(jobTitle: 'Backend Engineer'));
        container.read(cvCreationProvider.notifier).setUserProfile(_testProfile);

        late BuildContext childContext;
        await tester.pumpWidget(
          _buildRouterApp(
            container: container,
            home: Scaffold(
              body: Builder(
                builder: (rootCtx) => ElevatedButton(
                  onPressed: () {
                    Navigator.of(rootCtx).push(
                      MaterialPageRoute<void>(
                        builder: (ctx) {
                          childContext = ctx;
                          return const Scaffold(body: Text('preview'));
                        },
                      ),
                    );
                  },
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();

        final downloadFuture = container
            .read(cvDownloadProvider.notifier)
            .attemptDownload(context: childContext, styleId: 'ats');
        await tester.pump();

        expect(
          container.read(cvDownloadProvider).status,
          DownloadStatus.generating,
        );

        // User navigates back while PDF export is still in-flight.
        Navigator.of(childContext).pop();
        await tester.pumpAndSettle();
        expect(childContext.mounted, isFalse);

        // Backend resolves after unmount.
        fakeRepo.pdfCompleter!.complete(
          PDFGenerationResult(
            bytes: Uint8List.fromList([1, 2, 3]),
            pdfUrl: 'https://example.com/cv.pdf',
          ),
        );
        await downloadFuture;
        await tester.pump();

        expect(container.read(cvDownloadProvider).status, DownloadStatus.idle);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'unmounting context mid-export resets cvDownloadProvider from generating to idle on error',
      (tester) async {
        final fakeRepo = _FakeCVRepository()
          ..pdfCompleter = Completer<PDFGenerationResult>();
        final draftRepo = _InMemoryDraftRepository();

        final container = ProviderContainer(
          overrides: [
            authStateProvider.overrideWith((ref) => Stream.value(null)),
            cvRepositoryProvider.overrideWithValue(fakeRepo),
            draftRepositoryProvider.overrideWithValue(draftRepo),
            templatesProvider.overrideWith((ref) async => [_subscribedTemplate]),
          ],
        );
        addTearDown(container.dispose);

        await container.read(templatesProvider.future);
        await container.read(draftsProvider.future);
        container
            .read(cvCreationProvider.notifier)
            .startNewCV(const JobInput(jobTitle: 'Backend Engineer'));
        container.read(cvCreationProvider.notifier).setUserProfile(_testProfile);

        late BuildContext childContext;
        await tester.pumpWidget(
          _buildRouterApp(
            container: container,
            home: Scaffold(
              body: Builder(
                builder: (rootCtx) => ElevatedButton(
                  onPressed: () {
                    Navigator.of(rootCtx).push(
                      MaterialPageRoute<void>(
                        builder: (ctx) {
                          childContext = ctx;
                          return const Scaffold(body: Text('preview'));
                        },
                      ),
                    );
                  },
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();

        final downloadFuture = container
            .read(cvDownloadProvider.notifier)
            .attemptDownload(context: childContext, styleId: 'ats');
        await tester.pump();

        expect(
          container.read(cvDownloadProvider).status,
          DownloadStatus.generating,
        );

        Navigator.of(childContext).pop();
        await tester.pumpAndSettle();

        fakeRepo.pdfCompleter!.completeError(Exception('network error'));
        await downloadFuture;
        await tester.pump();

        expect(container.read(cvDownloadProvider).status, DownloadStatus.idle);
        expect(tester.takeException(), isNull);
      },
    );
  });

  group('Critical #6: JobInputController cancellation & disposal guards', () {
    testWidgets(
      'late Job 1 response after cancellation + Job 2 start does not overwrite Job 2 or save mixed draft',
      (tester) async {
        final completer1 = Completer<TailoredCVResult>();
        final completer2 = Completer<TailoredCVResult>();
        final fakeRepo = _FakeCVRepository()
          ..tailorCompleters.addAll([completer1, completer2]);
        final draftRepo = _InMemoryDraftRepository();

        final container = ProviderContainer(
          overrides: [
            authStateProvider.overrideWith((ref) => Stream.value(null)),
            cvRepositoryProvider.overrideWithValue(fakeRepo),
            draftRepositoryProvider.overrideWithValue(draftRepo),
          ],
        );
        addTearDown(container.dispose);

        await container
            .read(masterProfileProvider.notifier)
            .saveProfile(_testProfile);
        await container.read(draftsProvider.future);

        late BuildContext hostContext;
        await tester.pumpWidget(
          _buildRouterApp(
            container: container,
            home: Consumer(
              builder: (ctx, ref, _) {
                ref.watch(jobInputControllerProvider);
                hostContext = ctx;
                return const Scaffold(body: Text('job-input'));
              },
            ),
          ),
        );
        await tester.pump();

        // Start Job 1.
        final job1Future = container
            .read(jobInputControllerProvider.notifier)
            .submit(
              context: hostContext,
              title: 'Backend Engineer',
              company: 'Acme',
              description: 'Node and Go',
            );
        await tester.pump();

        // Dismiss CleverLoadingScreen ("batal").
        Navigator.of(hostContext).pop();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        // Start Job 2 while Job 1 is still in-flight.
        final job2Future = container
            .read(jobInputControllerProvider.notifier)
            .submit(
              context: hostContext,
              title: 'Frontend Engineer',
              company: 'Beta',
              description: 'Flutter and Dart',
            );
        await tester.pump();

        // Job 1 resolves late.
        completer1.complete(
          const TailoredCVResult(
            profile: UserProfile(fullName: 'Job 1 Profile', email: 'b@test.com'),
            summary: 'Stale Backend Summary',
          ),
        );
        await job1Future;
        await tester.pump();

        // Job 2's cvCreationProvider must remain intact and no mixed draft saved.
        final midState = container.read(cvCreationProvider);
        expect(midState.jobInput?.jobTitle, 'Frontend Engineer');
        expect(midState.summary, isNull);
        expect(midState.userProfile, isNull);
        expect(draftRepo.saved, isEmpty);

        // Now Job 2 resolves and saves cleanly.
        completer2.complete(
          const TailoredCVResult(
            profile: UserProfile(fullName: 'Job 2 Profile', email: 'b@test.com'),
            summary: 'Fresh Frontend Summary',
          ),
        );
        await job2Future;
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        final finalState = container.read(cvCreationProvider);
        expect(finalState.jobInput?.jobTitle, 'Frontend Engineer');
        expect(finalState.summary, 'Fresh Frontend Summary');
        expect(finalState.userProfile?.fullName, 'Job 2 Profile');
        expect(draftRepo.saved, hasLength(1));
        expect(draftRepo.saved.single.jobTitle, 'Frontend Engineer');
        expect(draftRepo.saved.single.summary, 'Fresh Frontend Summary');
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'disposing JobInputController mid-flight does not throw StateError and autosaves own snapshot',
      (tester) async {
        final completer = Completer<TailoredCVResult>();
        final fakeRepo = _FakeCVRepository()..tailorCompleters.add(completer);
        final draftRepo = _InMemoryDraftRepository();

        final container = ProviderContainer(
          overrides: [
            authStateProvider.overrideWith((ref) => Stream.value(null)),
            cvRepositoryProvider.overrideWithValue(fakeRepo),
            draftRepositoryProvider.overrideWithValue(draftRepo),
          ],
        );
        addTearDown(container.dispose);

        await container
            .read(masterProfileProvider.notifier)
            .saveProfile(_testProfile);
        await container.read(draftsProvider.future);

        late BuildContext jobPageContext;

        await tester.pumpWidget(
          _buildRouterApp(
            container: container,
            home: Scaffold(
              body: Builder(
                builder: (rootCtx) => ElevatedButton(
                  onPressed: () {
                    Navigator.of(rootCtx).push(
                      MaterialPageRoute<void>(
                        builder: (_) => Consumer(
                          builder: (ctx, ref, _) {
                            ref.watch(jobInputControllerProvider);
                            jobPageContext = ctx;
                            return const Scaffold(body: Text('job-page'));
                          },
                        ),
                      ),
                    );
                  },
                  child: const Text('go'),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('go'));
        await tester.pumpAndSettle();

        // Observe AutoDispose disposal when JobInputPage pops.
        final sub = container.listen(
          jobInputControllerProvider,
          (_, _) {},
        );
        sub.close();

        final submitFuture = container
            .read(jobInputControllerProvider.notifier)
            .submit(
              context: jobPageContext,
              title: 'Data Analyst',
              company: 'DataCo',
              description: 'SQL and Python',
            );
        await tester.pump();

        // Dismiss loading screen ("batal") AND pop JobInputPage so
        // AutoDispose JobInputController is disposed mid-flight.
        Navigator.of(jobPageContext).pop();
        await tester.pump();
        Navigator.of(jobPageContext).pop();
        await tester.pumpAndSettle();

        // Verify the AutoDispose provider has no listeners and is disposed.
        expect(container.exists(jobInputControllerProvider), isFalse);

        // Tailor resolves after JobInputController was disposed.
        completer.complete(
          const TailoredCVResult(
            profile: UserProfile(fullName: 'Budi Analyst', email: 'b@test.com'),
            summary: 'Tailored Analyst Summary',
          ),
        );
        await submitFuture;
        await tester.pump();

        expect(tester.takeException(), isNull);
        expect(draftRepo.saved, hasLength(1));
        expect(draftRepo.saved.single.jobTitle, 'Data Analyst');
        expect(draftRepo.saved.single.summary, 'Tailored Analyst Summary');
        expect(draftRepo.saved.single.userProfile.fullName, 'Budi Analyst');
      },
    );
  });

  group('Ad reward gating on free CV export', () {
    const freeTemplate = CVTemplate(
      id: 'ats',
      name: 'ATS',
      description: 'Clean ATS',
      thumbnailUrl: 'https://example.com/ats.png',
      isSubscribed: false,
      currentUsage: 0,
      maxFreeGenerations: 2,
    );

    testWidgets(
      'cancels free export and shows localized warning snackbar when ad is dismissed without reward',
      (tester) async {
        final fakeRepo = _FakeCVRepository();
        final draftRepo = _InMemoryDraftRepository();
        final fakeAdService = _FakeAdService(allowExport: false);

        final container = ProviderContainer(
          overrides: [
            authStateProvider.overrideWith((ref) => Stream.value(null)),
            adServiceProvider.overrideWithValue(fakeAdService),
            cvRepositoryProvider.overrideWithValue(fakeRepo),
            draftRepositoryProvider.overrideWithValue(draftRepo),
            templatesProvider.overrideWith((ref) async => [freeTemplate]),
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

        await container
            .read(cvDownloadProvider.notifier)
            .attemptDownload(context: pageContext, styleId: 'ats');
        await tester.pump();

        expect(fakeAdService.calls, 1);
        expect(fakeRepo.downloadCalls, 0);
        expect(container.read(cvDownloadProvider).status, DownloadStatus.idle);
        expect(
          find.text('Watch the full ad to download your free CV.'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'proceeds with free export when showForExport allows export (rewarded or fail-open)',
      (tester) async {
        final fakeRepo = _FakeCVRepository()
          ..pdfCompleter = Completer<PDFGenerationResult>();
        final draftRepo = _InMemoryDraftRepository();
        final fakeAdService = _FakeAdService(allowExport: true);

        final container = ProviderContainer(
          overrides: [
            authStateProvider.overrideWith((ref) => Stream.value(null)),
            adServiceProvider.overrideWithValue(fakeAdService),
            cvRepositoryProvider.overrideWithValue(fakeRepo),
            draftRepositoryProvider.overrideWithValue(draftRepo),
            templatesProvider.overrideWith((ref) async => [freeTemplate]),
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
                builder: (rootCtx) {
                  rootContext = rootCtx;
                  return ElevatedButton(
                    onPressed: () {
                      Navigator.of(rootCtx).push(
                        MaterialPageRoute<void>(
                          builder: (ctx) {
                            childContext = ctx;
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

        final future = container
            .read(cvDownloadProvider.notifier)
            .attemptDownload(context: childContext, styleId: 'ats');
        await tester.pump(const Duration(milliseconds: 350));

        expect(fakeAdService.calls, 1);
        expect(fakeRepo.downloadCalls, 1);
        expect(
          container.read(cvDownloadProvider).status,
          DownloadStatus.generating,
        );

        // Unmount before completing so OpenFilex/method-channels aren't touched.
        Navigator.of(rootContext).pop();
        await tester.pumpAndSettle();
        fakeRepo.pdfCompleter!.completeError(Exception('done'));
        await future;
      },
    );
  });
}

class _FakeAdService extends AdService {
  final bool allowExport;
  int calls = 0;

  _FakeAdService({required this.allowExport});

  @override
  Future<bool> showForExport(
    BuildContext context, {
    required String attemptId,
  }) async {
    calls++;
    return allowExport;
  }
}
