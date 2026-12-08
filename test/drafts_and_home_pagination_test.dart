import 'package:clever/domain/entities/completed_cv.dart';
import 'package:clever/domain/entities/cv_data.dart';
import 'package:clever/domain/entities/user_profile.dart';
import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:clever/presentation/common/widgets/clever/clever_pagination_bar.dart';
import 'package:clever/presentation/common/widgets/clever_page_header.dart';
import 'package:clever/presentation/drafts/providers/completed_cv_provider.dart';
import 'package:clever/presentation/drafts/widgets/completed_cv_card.dart';
import 'package:clever/presentation/drafts/widgets/completed_cvs_grid.dart';
import 'package:clever/presentation/drafts/widgets/drafts_content.dart';
import 'package:clever/presentation/home/widgets/recent_pdf_card.dart';
import 'package:clever/presentation/home/widgets/recent_pdfs_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

class _FakeCompletedCVNotifier extends CompletedCVNotifier {
  _FakeCompletedCVNotifier(this.items);
  final List<CompletedCV> items;

  @override
  Future<List<CompletedCV>> build() async => items;
}

CompletedCV _makeCv(
  int index, {
  String templateId = 'ats',
  DateTime? generatedAt,
}) {
  return CompletedCV(
    id: 'cv_$index',
    jobTitle: 'Software Engineer $index',
    templateId: templateId,
    pdfPath: '/tmp/cv_$index.pdf',
    generatedAt:
        generatedAt ?? DateTime(2026, 12, 1).add(Duration(hours: index)),
  );
}

CVData _makeDraft(int index, {String? jobTitle, DateTime? createdAt}) {
  return CVData(
    id: 'draft_$index',
    userProfile: const UserProfile(fullName: 'Test User', email: 't@test.com'),
    summary: 'Summary $index',
    styleId: 'ATS',
    createdAt: createdAt ?? DateTime(2026, 12, 1).add(Duration(hours: index)),
    jobTitle: jobTitle ?? 'Role $index',
  );
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  Widget wrap(Widget child, {Locale locale = const Locale('id')}) {
    return MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: child),
    );
  }

  group('CleverPaginationBar.buildPageSlots', () {
    test('returns sequential slots when totalPages <= 5', () {
      expect(CleverPaginationBar.buildPageSlots(0, 1), [0]);
      expect(CleverPaginationBar.buildPageSlots(1, 3), [0, 1, 2]);
      expect(CleverPaginationBar.buildPageSlots(2, 5), [0, 1, 2, 3, 4]);
    });

    test('truncates middle with ellipsis for larger page counts', () {
      expect(CleverPaginationBar.buildPageSlots(0, 8), [0, 1, 2, null, 7]);
      expect(CleverPaginationBar.buildPageSlots(1, 8), [0, 1, 2, null, 7]);
      expect(CleverPaginationBar.buildPageSlots(3, 8), [0, null, 3, null, 7]);
      expect(CleverPaginationBar.buildPageSlots(6, 8), [0, null, 5, 6, 7]);
      expect(CleverPaginationBar.buildPageSlots(7, 8), [0, null, 5, 6, 7]);
      expect(CleverPaginationBar.buildPageSlots(5, 12), [0, null, 5, null, 11]);
    });
  });

  testWidgets('RecentPdfsSection caps carousel to 3 newest PDFs', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    // Deliberately unsorted input to verify newest-first sorting + cap of 3.
    final items = [
      _makeCv(1, generatedAt: DateTime(2026, 12, 1, 1)),
      _makeCv(9, generatedAt: DateTime(2026, 12, 1, 9)),
      _makeCv(3, generatedAt: DateTime(2026, 12, 1, 3)),
      _makeCv(10, generatedAt: DateTime(2026, 12, 1, 10)),
      _makeCv(2, generatedAt: DateTime(2026, 12, 1, 2)),
      _makeCv(8, generatedAt: DateTime(2026, 12, 1, 8)),
      _makeCv(4, generatedAt: DateTime(2026, 12, 1, 4)),
      _makeCv(5, generatedAt: DateTime(2026, 12, 1, 5)),
      _makeCv(6, generatedAt: DateTime(2026, 12, 1, 6)),
      _makeCv(7, generatedAt: DateTime(2026, 12, 1, 7)),
    ];

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          completedCVProvider.overrideWith(
            () => _FakeCompletedCVNotifier(items),
          ),
        ],
        child: wrap(const SizedBox(width: 720, child: RecentPdfsSection())),
      ),
    );
    await tester.pumpAndSettle();

    expect(RecentPdfsSection.maxCards, 3);
    expect(find.byType(RecentPdfCard), findsNWidgets(3));
    expect(find.text('Software Engineer 10'), findsOneWidget);
    expect(find.text('Software Engineer 9'), findsOneWidget);
    expect(find.text('Software Engineer 8'), findsOneWidget);
    expect(find.text('Software Engineer 7'), findsNothing);
  });

  testWidgets('RecentPdfsSection empty state centers its illustration', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          completedCVProvider.overrideWith(
            () => _FakeCompletedCVNotifier(const []),
          ),
        ],
        child: wrap(const SizedBox(width: 720, child: RecentPdfsSection())),
      ),
    );
    await tester.pumpAndSettle();

    // The section column is crossAxisAlignment.start — the empty block must
    // still center against the full section width, not hug its widest child.
    final section = tester.getRect(find.byType(RecentPdfsSection));
    final image = tester.getRect(find.byType(Image));
    final title = tester.getRect(find.text('belum ada cv terbaru'));
    expect(image.center.dx, closeTo(section.center.dx, 1));
    expect(title.center.dx, closeTo(section.center.dx, 1));
  });

  testWidgets('CompletedCVsGrid paginates 14 PDFs (6 per page) and resets on search', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 840);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final items = List.generate(14, (i) => _makeCv(i + 1));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          completedCVProvider.overrideWith(
            () => _FakeCompletedCVNotifier(items),
          ),
        ],
        child: wrap(const CompletedCVsGrid()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(CompletedCVCard), findsNWidgets(6));
    expect(find.text('14 pdf'), findsOneWidget);
    expect(find.text('hal 1/3'), findsOneWidget);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(find.text('1–6 dari 14'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('pagination_next')));
    await tester.pumpAndSettle();

    expect(find.byType(CompletedCVCard), findsNWidgets(6));
    expect(find.text('hal 2/3'), findsOneWidget);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(find.text('7–12 dari 14'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('pagination_page_2')));
    await tester.pumpAndSettle();

    expect(find.byType(CompletedCVCard), findsNWidgets(2));
    expect(find.text('hal 3/3'), findsOneWidget);
    expect(find.text('13–14 dari 14'), findsOneWidget);

    // Search resets back to page 1.
    await tester.enterText(find.byType(TextFormField), '14');
    await tester.pumpAndSettle();
    expect(find.byType(CompletedCVCard), findsOneWidget);
    expect(find.text('Software Engineer 14'), findsOneWidget);
    expect(find.text('1 dari 14 pdf'), findsOneWidget);
  });

  testWidgets('DraftsContent paginates 10 folders (6 per page)', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 840);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final folders = <String, List<CVData>>{
      for (var i = 1; i <= 10; i++)
        'Folder $i': [_makeDraft(i, jobTitle: 'Folder $i')],
    };

    await tester.pumpWidget(
      wrap(
        DraftsContent(
          folders: folders,
          currentDrafts: const [],
          selectedFolderName: null,
          searchQuery: '',
          totalFolderCount: 10,
          isLoading: false,
          onSearchChanged: (_) {},
          onFolderSelected: (_) {},
          onDraftSelected: (_) {},
          onDraftDeleted: (_) {},
          onFolderDeleted: (_, __) {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('10 folder'), findsOneWidget);
    expect(find.text('hal 1/2'), findsOneWidget);
    expect(find.text('Folder 10'), findsOneWidget);
    expect(find.text('Folder 5'), findsOneWidget);
    expect(find.text('Folder 4'), findsNothing);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(find.text('1–6 dari 10'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('pagination_next')));
    await tester.pumpAndSettle();

    expect(find.text('hal 2/2'), findsOneWidget);
    expect(find.text('7–10 dari 10'), findsOneWidget);
    expect(find.text('Folder 4'), findsOneWidget);
    expect(find.text('Folder 1'), findsOneWidget);
    expect(find.text('Folder 10'), findsNothing);
  });

  testWidgets('DraftsContent paginates 11 drafts inside a folder (8 per page) with continuous versions', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 840);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final drafts = List.generate(
      11,
      (i) => _makeDraft(i + 1, jobTitle: 'Software Engineer'),
    );

    await tester.pumpWidget(
      wrap(
        DraftsContent(
          folders: {'Software Engineer': drafts},
          currentDrafts: drafts,
          selectedFolderName: 'Software Engineer',
          searchQuery: '',
          totalFolderCount: 1,
          isLoading: false,
          onSearchChanged: (_) {},
          onFolderSelected: (_) {},
          onDraftSelected: (_) {},
          onDraftDeleted: (_) {},
          onFolderDeleted: (_, __) {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('11 draf'), findsOneWidget);
    expect(find.text('hal 1/2'), findsOneWidget);
    expect(find.text('V11'), findsOneWidget);
    expect(find.text('V04'), findsOneWidget);
    expect(find.text('V03'), findsNothing);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -500));
    await tester.pumpAndSettle();
    expect(find.text('1–8 dari 11'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('pagination_next')));
    await tester.pumpAndSettle();

    expect(find.text('hal 2/2'), findsOneWidget);
    expect(find.text('9–11 dari 11'), findsOneWidget);
    expect(find.text('V03'), findsOneWidget);
    expect(find.text('V02'), findsOneWidget);
    expect(find.text('V01'), findsOneWidget);
    expect(find.text('V11'), findsNothing);
  });

  testWidgets('CleverPageHeader gives title full remaining width at 360px instead of splitting with Spacer', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      wrap(
        const Column(
          children: [
            CleverPageHeader(
              title: 'cv saya',
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(width: 40, height: 40),
                  SizedBox(width: 8),
                  SizedBox(width: 40, height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    // 360 - 22 (left) - 22 (right) - 12 (gap) - 88 (trailing) = 216px.
    // Previously Flexible + Spacer halved this to ~108px, truncating "cv saya".
    final titleWidth = tester.getSize(find.text('cv saya')).width;
    expect(titleWidth, closeTo(216.0, 2.0));
  });
}
