import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:clever/presentation/common/widgets/clever/clever_button.dart';
import 'package:clever/presentation/common/widgets/clever/clever_progress_bar.dart';
import 'package:clever/presentation/common/widgets/clever_page_header.dart';
import 'package:clever/presentation/common/widgets/clever_page_scaffold.dart';
import 'package:clever/presentation/legal/data/clever_legal_doc.dart';
import 'package:clever/presentation/legal/data/legal_doc_data.dart';
import 'package:clever/presentation/legal/pages/clever_legal_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  Widget wrap(Widget child, {Locale locale = const Locale('id')}) {
    return MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: child,
    );
  }

  group('CleverLegalPage slide isolation & layout', () {
    testWidgets(
      'only slide content swipes while header, progress bar, and CTA stay fixed on screen at 360x640',
      (tester) async {
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          wrap(const CleverLegalPage(doc: CleverLegalDoc.privacy)),
        );
        await tester.pumpAndSettle();

        final ctx = tester.element(find.byType(CleverLegalPage));
        final l10n = AppLocalizations.of(ctx)!;
        final privacyData = buildLegalDoc(l10n, CleverLegalDoc.privacy);

        // Header follows the global CleverPageHeader rule.
        expect(find.byType(CleverPageHeader), findsOneWidget);
        expect(find.byIcon(Icons.arrow_back_rounded), findsOneWidget);
        expect(find.byIcon(Icons.arrow_back_ios_new_rounded), findsNothing);
        expect(find.text(l10n.legalPrivacyDocName.toLowerCase()), findsOneWidget);

        // Progress bar, CTA, switch link, and version line must live OUTSIDE PageView.
        expect(
          find.descendant(
            of: find.byType(PageView),
            matching: find.byType(CleverProgressBar),
          ),
          findsNothing,
        );
        expect(
          find.descendant(
            of: find.byType(PageView),
            matching: find.byType(CleverButton),
          ),
          findsNothing,
        );
        expect(
          find.descendant(
            of: find.byType(PageView),
            matching: find.text(l10n.legalSwitchToTerms),
          ),
          findsNothing,
        );
        expect(
          find.descendant(
            of: find.byType(PageView),
            matching: find.text(privacyData.versionLine),
          ),
          findsNothing,
        );

        final ctaFinder = find.byType(CleverButton);
        final progressFinder = find.byType(CleverProgressBar);
        final switchFinder = find.text(l10n.legalSwitchToTerms);
        final versionFinder = find.text(privacyData.versionLine);

        final ctaRectBefore = tester.getRect(ctaFinder);
        final progressRectBefore = tester.getRect(progressFinder);
        final switchRectBefore = tester.getRect(switchFinder);
        final versionRectBefore = tester.getRect(versionFinder);

        // No off-screen bottom controls on compact 360x640 viewport.
        expect(ctaRectBefore.bottom, lessThanOrEqualTo(640.0));
        expect(switchRectBefore.bottom, lessThanOrEqualTo(640.0));
        expect(versionRectBefore.bottom, lessThanOrEqualTo(640.0));
        expect(find.text('01/12'), findsOneWidget);
        expect(find.text(privacyData.sections[0].slideTitle), findsOneWidget);

        // Swipe PageView left to slide 2.
        await tester.drag(find.byType(PageView), const Offset(-360, 0));
        await tester.pumpAndSettle();

        expect(find.text('02/12'), findsOneWidget);
        expect(find.text(privacyData.sections[1].slideTitle), findsOneWidget);
        expect(tester.getRect(ctaFinder), equals(ctaRectBefore));
        expect(tester.getRect(progressFinder), equals(progressRectBefore));

        // Switch document resets to 01/13 and updates header title.
        await tester.tap(switchFinder);
        await tester.pumpAndSettle();

        expect(find.text('01/13'), findsOneWidget);
        expect(find.text(l10n.legalTermsDocName.toLowerCase()), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'back button pops cleanly via Navigator.push without GoRouter',
      (tester) async {
        await tester.pumpWidget(
          wrap(
            Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const CleverLegalPage(
                            doc: CleverLegalDoc.terms,
                          ),
                        ),
                      );
                    },
                    child: const Text('OPEN_LEGAL'),
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('OPEN_LEGAL'));
        await tester.pumpAndSettle();
        expect(find.byType(CleverLegalPage), findsOneWidget);

        await tester.tap(find.byIcon(Icons.arrow_back_rounded));
        await tester.pumpAndSettle();
        expect(find.byType(CleverLegalPage), findsNothing);
        expect(find.text('OPEN_LEGAL'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  });

  group('CleverPageHeader global auto-fit rule', () {
    for (final testCase in [
      (title: 'bantuan & dukungan', trailingWidth: 0.0),
      (title: 'transaction history', trailingWidth: 0.0),
      (title: 'pilih template', trailingWidth: 110.0),
    ]) {
      testWidgets(
        'fits "${testCase.title}" (trailing: ${testCase.trailingWidth}px) cleanly on 360px width',
        (tester) async {
          tester.view.physicalSize = const Size(360, 640);
          tester.view.devicePixelRatio = 1.0;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);

          await tester.pumpWidget(
            wrap(
              Scaffold(
                body: Column(
                  children: [
                    CleverPageHeader(
                      title: testCase.title,
                      showBack: true,
                      trailing: testCase.trailingWidth > 0
                          ? SizedBox(
                              width: testCase.trailingWidth,
                              height: 28,
                            )
                          : null,
                    ),
                  ],
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          final titleFinder = find.text(testCase.title);
          expect(titleFinder, findsOneWidget);

          final textWidget = tester.widget<Text>(titleFinder);
          final fontSize = textWidget.style?.fontSize ?? 0.0;
          expect(fontSize, inInclusiveRange(18.0, 26.0));

          final titleRect = tester.getRect(titleFinder);
          expect(titleRect.right, lessThanOrEqualTo(360.0));
          expect(tester.takeException(), isNull);
        },
      );
    }
  });

  group('CleverPageScaffold global layout', () {
    testWidgets(
      'keeps header and bottomBar pinned on screen while 2000px body scrolls',
      (tester) async {
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          wrap(
            CleverPageScaffold(
              title: 'global layout test',
              showBack: true,
              scrollable: true,
              body: const SizedBox(
                height: 2000,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('TOP_CONTENT'),
                    Text('BOTTOM_CONTENT'),
                  ],
                ),
              ),
              bottomBar: CleverButton(
                label: 'continue action',
                onTap: () {},
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final headerRect = tester.getRect(find.byType(CleverPageHeader));
        final bottomBarRect = tester.getRect(find.byType(CleverButton));

        expect(headerRect.top, equals(0.0));
        expect(bottomBarRect.bottom, lessThanOrEqualTo(640.0));
        expect(find.text('TOP_CONTENT'), findsOneWidget);

        await tester.drag(
          find.byType(SingleChildScrollView),
          const Offset(0, -1500),
        );
        await tester.pumpAndSettle();

        // Header and bottomBar remain pinned in place after scrolling.
        expect(tester.getRect(find.byType(CleverPageHeader)), equals(headerRect));
        expect(tester.getRect(find.byType(CleverButton)), equals(bottomBarRect));
        expect(tester.takeException(), isNull);
      },
    );
  });
}
