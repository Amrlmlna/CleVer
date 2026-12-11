import 'package:clever/domain/entities/completed_cv.dart';
import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:clever/presentation/common/widgets/clever_page_header.dart';
import 'package:clever/presentation/drafts/providers/completed_cv_provider.dart';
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
