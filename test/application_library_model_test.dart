import 'package:clever/core/router/app_routes.dart';
import 'package:clever/core/router/clever_route_transitions.dart';
import 'package:clever/data/repositories/api_completed_cv_repository.dart';
import 'package:clever/domain/entities/app_user.dart';
import 'package:clever/domain/entities/completed_cv.dart';
import 'package:clever/domain/entities/cv_data.dart';
import 'package:clever/domain/entities/job_application.dart';
import 'package:clever/domain/entities/tailored_cv_result.dart';
import 'package:clever/domain/entities/user_profile.dart';
import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:clever/presentation/auth/providers/auth_state_provider.dart';
import 'package:clever/presentation/cv/providers/cv_generation_provider.dart';
import 'package:clever/presentation/drafts/pages/drafts_page.dart';
import 'package:clever/presentation/drafts/providers/application_library_provider.dart';
import 'package:clever/presentation/drafts/providers/completed_cv_provider.dart';
import 'package:clever/presentation/drafts/providers/completed_cv_sync_provider.dart';
import 'package:clever/presentation/drafts/providers/draft_provider.dart';
import 'package:clever/presentation/drafts/widgets/draft_folder_pocket.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Drafts extends DraftsNotifier {
  _Drafts(this.drafts);
  final List<CVData> drafts;

  @override
  Future<List<CVData>> build() async => drafts;

  @override
  Future<void> refresh() async {}
}

class _Pdfs extends CompletedCVNotifier {
  _Pdfs(this.pdfs);
  final List<CompletedCV> pdfs;

  @override
  Future<List<CompletedCV>> build() async => pdfs;
}

class _Applications extends ApplicationLibraryNotifier {
  _Applications(this.library);
  final ApplicationLibrary library;

  @override
  Future<ApplicationLibrary> build() async => library;

  @override
  Future<void> refresh() async {}
}

class _CloudPdfs extends ApiCompletedCVRepository {
  _CloudPdfs(this.pdfs);
  final List<CompletedCV> pdfs;

  @override
  Future<List<CompletedCV>> getCompletedCVs(String uid) async => pdfs;
}

void main() {
  test(
    'folder identity separates employers and drafts without an employer',
    () {
      final acme = cvFolderKey(' Software  Engineer ', 'Acme', 'draft-1');
      expect(cvFolderKey('software engineer', 'acme ', 'draft-2'), acme);
      expect(cvFolderKey('Software Engineer', 'Other', 'draft-1'), isNot(acme));
      expect(
        cvFolderKey('Design', null, 'draft-1'),
        isNot(cvFolderKey('Design', null, 'draft-2')),
      );
    },
  );

  test(
    'legacy PDF JSON stays unlinked and current export context round-trips',
    () {
      final legacy = CompletedCV.fromJson({
        'id': 'legacy',
        'jobTitle': 'Engineer',
      });
      expect(legacy.sourceDraftId, isNull);
      final linked = legacy.copyWith(sourceDraftId: 'draft-1', company: 'Acme');
      expect(CompletedCV.fromJson(linked.toJson()), linked);
    },
  );

  test('two PDF versions resolve to the same tracked application', () {
    final app = JobApplication.fromJson({
      'id': 'app-1',
      'jobTitle': 'Engineer',
      'company': 'Acme',
      'sourceDraftId': 'draft-1',
      'submittedOn': '2026-12-11',
      'status': 'accepted',
      'revision': 2,
      'pdfIds': ['pdf-1', 'pdf-2'],
    });
    final library = ApplicationLibrary([app], []);
    expect(
      library.forPdf('pdf-1').single.status,
      JobApplicationStatus.accepted,
    );
    expect(library.forPdf('pdf-2').single, same(app));
    expect(library.forPdf('legacy'), isEmpty);
  });

  testWidgets('empty workspace shows the folder illustration and guidance', (
    tester,
  ) async {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          draftsProvider.overrideWith(() => _Drafts([])),
          completedCVProvider.overrideWith(() => _Pdfs([])),
          applicationLibraryProvider.overrideWith(
            () => _Applications(ApplicationLibrary([], [])),
          ),
          authStateProvider.overrideWith((_) => Stream.value(null)),
        ],
        child: const MaterialApp(
          locale: Locale('id'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: DraftsPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Belum ada folder lamaran'), findsOneWidget);
    expect(
      find.image(const AssetImage('assets/images/empty_drafts_folder.png')),
      findsOneWidget,
    );
    expect(find.text('Tidak ada folder yang cocok'), findsNothing);
  });

  testWidgets(
    'workspace matches legacy exports and keeps ambiguous PDFs in the archive',
    (tester) async {
      GoogleFonts.config.allowRuntimeFetching = false;
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(380, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final draft = CVData(
        id: 'draft-1',
        userProfile: const UserProfile(
          fullName: 'Clever User',
          email: 'cv@example.com',
        ),
        summary: 'An existing tailored summary',
        styleId: 'ats',
        createdAt: DateTime(2026, 12, 1),
        jobTitle: 'Engineer',
        company: 'Acme',
      );
      final design = draft.copyWith(id: 'draft-2', jobTitle: 'Designer');
      final otherDesign = design.copyWith(id: 'draft-3', company: 'Other');
      final additionalDrafts = [
        for (var i = 4; i <= 12; i++)
          draft.copyWith(
            id: 'draft-$i',
            jobTitle: 'Role $i',
            createdAt: draft.createdAt.subtract(Duration(days: i)),
          ),
      ];
      final pdfs = [
        CompletedCV(
          id: 'pdf-1',
          jobTitle: '  engineer ',
          templateId: 'ats',
          pdfPath: '',
          generatedAt: draft.createdAt,
        ),
        CompletedCV(
          id: 'pdf-2',
          jobTitle: draft.jobTitle,
          company: draft.company,
          sourceDraftId: draft.id,
          templateId: 'ats',
          pdfPath: '',
          generatedAt: draft.createdAt,
        ),
        CompletedCV(
          id: 'ambiguous',
          jobTitle: design.jobTitle,
          templateId: 'ATS',
          pdfPath: '',
          generatedAt: draft.createdAt,
        ),
        CompletedCV(
          id: 'known-company',
          jobTitle: design.jobTitle,
          company: 'other',
          templateId: 'ats',
          pdfPath: '',
          generatedAt: draft.createdAt,
        ),
      ];
      final application = JobApplication.fromJson({
        'id': 'app-1',
        'jobTitle': draft.jobTitle,
        'company': draft.company,
        'sourceDraftId': draft.id,
        'submittedOn': '2026-12-01',
        'status': 'pending',
        'revision': 1,
        'pdfIds': ['pdf-1', 'pdf-2'],
      });
      final container = ProviderContainer(
        overrides: [
          draftsProvider.overrideWith(
            () => _Drafts([draft, design, otherDesign, ...additionalDrafts]),
          ),
          authStateProvider.overrideWith(
            (_) => Stream.value(
              const AppUser(uid: 'test', email: 'cv@example.com'),
            ),
          ),
          completedCVProvider.overrideWith(() => _Pdfs([pdfs.first])),
          apiCompletedCVRepositoryProvider.overrideWithValue(_CloudPdfs(pdfs)),
          applicationLibraryProvider.overrideWith(
            () => _Applications(ApplicationLibrary([application], [])),
          ),
        ],
      );
      addTearDown(container.dispose);
      final rootNavigatorKey = GlobalKey<NavigatorState>();
      const navbarKey = ValueKey('test-navbar');
      const flight = ValueKey('draft-folder-flight');
      const fade = ValueKey('scroll-bottom-fade');
      final router = GoRouter(
        navigatorKey: rootNavigatorKey,
        initialLocation: AppRoutes.drafts,
        routes: [
          StatefulShellRoute.indexedStack(
            builder: (_, _, shell) => Scaffold(
              extendBody: true,
              body: shell,
              bottomNavigationBar: const SizedBox(key: navbarKey, height: 70),
            ),
            branches: [
              StatefulShellBranch(
                routes: [
                  GoRoute(
                    path: AppRoutes.drafts,
                    builder: (_, _) => const DraftsPage(),
                    routes: [
                      GoRoute(
                        path: 'folder',
                        parentNavigatorKey: rootNavigatorKey,
                        pageBuilder: (_, state) {
                          final fromGrid =
                              state.extra == CleverTransitionKind.folder;
                          return buildCleverPage(
                            child: DraftFolderPage(
                              folderKey: state.uri.queryParameters['folder'],
                              animateFromGrid: fromGrid,
                            ),
                            state: state,
                            kind: fromGrid
                                ? CleverTransitionKind.folder
                                : CleverTransitionKind.fade,
                          );
                        },
                      ),
                      GoRoute(
                        path: 'archive',
                        parentNavigatorKey: rootNavigatorKey,
                        builder: (_, _) => const DraftArchivePage(),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          GoRoute(
            path: AppRoutes.createUserData,
            builder: (_, state) => Scaffold(
              body: Text((state.extra! as TailoredCVResult).summary),
            ),
          ),
          GoRoute(
            path: AppRoutes.createStyleSelection,
            builder: (_, _) => const Scaffold(body: Text('Template gallery')),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(
            routerConfig: router,
            locale: const Locale('id'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('12 folder'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'no-such-company');
      await tester.pumpAndSettle();
      expect(find.text('Tidak ada folder yang cocok'), findsOneWidget);
      expect(find.text('Belum ada folder lamaran'), findsNothing);
      await tester.enterText(find.byType(TextField), '');
      tester.testTextInput.hide();
      await tester.pumpAndSettle();
      expect(find.text('12 folder'), findsOneWidget);
      expect(find.byKey(fade), findsOneWidget);
      expect(find.textContaining('1 PDF'), findsOneWidget);
      await tester
          .widget<RefreshIndicator>(find.byType(RefreshIndicator))
          .onRefresh();
      await tester.pumpAndSettle();
      expect(find.textContaining('2 PDF'), findsOneWidget);
      final archive = find.byWidgetPredicate(
        (widget) => widget is DraftFolderPocket && widget.archive,
      );
      final archiveArrow = find.descendant(
        of: archive,
        matching: find.byIcon(Icons.chevron_right),
      );
      expect(
        tester.getRect(archive).right - tester.getRect(archiveArrow).right,
        lessThan(20),
      );
      expect(
        tester.getTopLeft(find.text('PDF tanpa folder')).dy,
        lessThan(tester.getTopLeft(find.text(draft.jobTitle)).dy),
      );

      final search = find.byType(TextField);
      await tester.enterText(search, 'Engineer');
      final searchFocus = tester
          .widget<EditableText>(find.byType(EditableText))
          .focusNode;
      tester.view.viewInsets = const FakeViewPadding(bottom: 260);
      await tester.pumpAndSettle();
      expect(searchFocus.hasFocus, isTrue);
      tester.view.resetViewInsets();
      await tester.pumpAndSettle();
      expect(searchFocus.hasFocus, isFalse);
      expect(tester.testTextInput.isVisible, isFalse);
      expect(find.text('Engineer'), findsNWidgets(2));
      expect(find.text('Designer'), findsNothing);

      await tester.tap(find.text('PDF tanpa folder'));
      await tester.pumpAndSettle();
      expect(find.text('Designer'), findsOneWidget);
      expect(find.textContaining('ATS Harvard'), findsOneWidget);
      expect(find.text(draft.jobTitle), findsNothing);
      router.pop();
      await tester.pumpAndSettle();
      expect(searchFocus.hasFocus, isFalse);
      expect(tester.testTextInput.isVisible, isFalse);
      await tester.enterText(search, '');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
      final emptyFolder = cvFolderKey(
        design.jobTitle,
        design.company,
        design.id,
      );
      router.push(AppRoutes.folderFor(emptyFolder));
      await tester.pump();
      expect(find.byKey(flight), findsNothing);
      await tester.pumpAndSettle();
      final emptyTitle = find.text('Belum ada PDF');
      expect(emptyTitle, findsOneWidget);
      expect(tester.getCenter(emptyTitle).dx, closeTo(190, 1));
      router.pop();
      await tester.pumpAndSettle();
      await tester.longPress(find.text(draft.jobTitle));
      await tester.pumpAndSettle();
      final pageContext = tester.element(find.byType(DraftsPage));
      expect(
        find.text(AppLocalizations.of(pageContext)!.workspaceDeleteData),
        findsOneWidget,
      );
      await tester.tap(
        find.byTooltip(
          MaterialLocalizations.of(pageContext).closeButtonTooltip,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(draft.jobTitle));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 110));
      expect(find.byKey(flight), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.text('2'), findsOneWidget);
      expect(find.text('1'), findsOneWidget);
      expect(find.textContaining('ATS Harvard'), findsNWidgets(2));
      expect(
        tester.getSize(find.text('Pilih Template')).height,
        tester.getSize(find.text('Review Data')).height,
      );
      tester.view.physicalSize = const Size(380, 640);
      await tester.pumpAndSettle();
      final reviewButton = find.text('Review Data');
      final reviewPosition = tester.getTopLeft(reviewButton);
      final pdfList = find.byType(ListView);
      final pdfScroll = tester.state<ScrollableState>(
        find.descendant(of: pdfList, matching: find.byType(Scrollable)),
      );
      await tester.drag(pdfList, const Offset(0, -110));
      await tester.pumpAndSettle();
      expect(pdfScroll.position.pixels, greaterThan(0));
      expect(tester.getTopLeft(reviewButton), reviewPosition);
      tester.view.physicalSize = const Size(380, 900);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Review Data'));
      await tester.pumpAndSettle();
      expect(find.text(draft.summary), findsOneWidget);

      router.pop();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Pilih Template'));
      await tester.pumpAndSettle();
      expect(find.text('Template gallery'), findsOneWidget);
      final state = container.read(cvCreationProvider);
      expect(state.currentDraftId, draft.id);
      expect(state.summary, draft.summary);
      expect(
        state.exportReturnPath,
        AppRoutes.folderFor(application.folderKey),
      );

      router.pop();
      await tester.pumpAndSettle();
      router.pop();
      await tester.pumpAndSettle();
      final grid = find.byKey(const PageStorageKey('draft-folder-grid'));
      final position = tester
          .state<ScrollableState>(
            find.descendant(
              of: grid,
              matching: find.byWidgetPredicate(
                (widget) =>
                    widget is Scrollable &&
                    widget.axisDirection == AxisDirection.down,
              ),
            ),
          )
          .position;
      position.jumpTo(position.maxScrollExtent);
      await tester.pumpAndSettle();
      expect(find.byKey(fade), findsNothing);
      final last = find.text('Role 12');
      final lastHome = tester.getCenter(last);
      expect(
        lastHome.dy,
        lessThan(tester.getTopLeft(find.byKey(navbarKey)).dy),
      );
      await tester.tap(last);
      await tester.pumpAndSettle();
      router.pop();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byKey(flight), findsOneWidget);
      await tester.pumpAndSettle();
      expect(tester.getCenter(last), lastHome);

      final dispatcher = tester.platformDispatcher;
      dispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(dispatcher.clearAccessibilityFeaturesTestValue);
      await tester.pumpAndSettle();
      await tester.tap(last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byKey(flight), findsNothing);
      await tester.pumpAndSettle();
      router.pop();
      await tester.pumpAndSettle();
      dispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(dispatcher.clearTextScaleFactorTestValue);
      await tester.pumpAndSettle();
      final delegate =
          tester.widget<SliverGrid>(find.byType(SliverGrid)).gridDelegate
              as SliverGridDelegateWithFixedCrossAxisCount;
      expect(delegate.crossAxisCount, 1);
    },
  );
}
