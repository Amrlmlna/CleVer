import 'package:clever/domain/entities/cv_template.dart';
import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:clever/presentation/templates/providers/template_provider.dart';
import 'package:clever/presentation/templates/widgets/locked_overlay.dart';
import 'package:clever/presentation/templates/widgets/style_selection_content.dart';
import 'package:clever/presentation/templates/widgets/template_grid_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

List<CVTemplate> _sampleTemplates({
  required int currentUsage,
  required bool isSubscribed,
  DateTime? expiry,
}) {
  return [
    CVTemplate(
      id: 'ats',
      name: 'ATS Harvard',
      description: 'Clean Harvard standard built for maximum ATS readability.',
      thumbnailUrl: '',
      tags: const ['ATS', 'Simple'],
      currentUsage: currentUsage,
      maxFreeGenerations: 2,
      isSubscribed: isSubscribed,
      subscriptionExpiry: expiry,
      supportsPhoto: false,
    ),
    CVTemplate(
      id: 'bumn',
      name: 'ATS BUMN',
      description: 'Formal single-column Indonesian ATS.',
      thumbnailUrl: '',
      tags: const ['ATS', 'BUMN', 'Photo'],
      currentUsage: currentUsage,
      maxFreeGenerations: 2,
      isSubscribed: isSubscribed,
      subscriptionExpiry: expiry,
      supportsPhoto: true,
    ),
    CVTemplate(
      id: 'banking_odp',
      name: 'Banking & ODP',
      description: 'Executive format for banking ODP and MT programs.',
      thumbnailUrl: '',
      isPremium: true,
      tags: const ['Banking', 'Corporate', 'Photo'],
      currentUsage: currentUsage,
      maxFreeGenerations: 2,
      isSubscribed: isSubscribed,
      subscriptionExpiry: expiry,
      supportsPhoto: true,
    ),
  ];
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  Widget wrapGallery(
    WidgetTester tester, {
    required List<CVTemplate> templates,
    Size viewport = const Size(402, 874),
  }) {
    tester.view.physicalSize = viewport;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    return ProviderScope(
      overrides: [
        templatesProvider.overrideWith((ref) async => templates),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('id'),
        home: StyleSelectionContent(onExport: () {}),
      ),
    );
  }

  testWidgets(
    'LockedOverlay uses matte paper veil and monochrome lock icon with zero blur or Pro pill',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 160,
              height: 240,
              child: LockedOverlay(),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(BackdropFilter), findsNothing);
      expect(find.byIcon(Icons.lock_outline_rounded), findsOneWidget);
      expect(find.text('Pro'), findsNothing);
    },
  );

  testWidgets(
    'unlocked gallery shows quota progress, ATS Harvard #1 spotlight, and borderless grid',
    (tester) async {
      await tester.pumpWidget(
        wrapGallery(
          tester,
          templates: _sampleTemplates(currentUsage: 0, isSubscribed: false),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      expect(find.text('2 dari 2 ekspor gratis tersisa'), findsOneWidget);
      expect(find.text('paling sering dipilih'), findsOneWidget);
      expect(find.text('pratinjau ATS Harvard'), findsOneWidget);
      expect(find.byIcon(Icons.check_rounded), findsOneWidget);
      expect(find.byType(LockedOverlay), findsNothing);
      expect(find.text('semua template'), findsOneWidget);
      expect(find.text('3 format'), findsOneWidget);
      expect(find.byType(TemplateGridItem), findsWidgets);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'category tab filters grid cleanly and hides spotlight shelf',
    (tester) async {
      await tester.pumpWidget(
        wrapGallery(
          tester,
          templates: _sampleTemplates(currentUsage: 0, isSubscribed: false),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      await tester.tap(find.text('bumn & bank'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      expect(find.text('paling sering dipilih'), findsNothing);
      expect(find.text('2 format'), findsOneWidget);
      expect(find.byType(TemplateGridItem), findsNWidgets(2));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'locked gallery shows upgrade strip, monochrome lock overlays, and fits 360x640 cleanly',
    (tester) async {
      await tester.pumpWidget(
        wrapGallery(
          tester,
          templates: _sampleTemplates(currentUsage: 2, isSubscribed: false),
          viewport: const Size(360, 640),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      expect(find.text('kuota gratis sudah habis'), findsOneWidget);
      expect(find.text('buka semua template · Pro'), findsOneWidget);
      expect(find.byType(LockedOverlay), findsWidgets);
      expect(find.byType(BackdropFilter), findsNothing);
      expect(find.byIcon(Icons.check_rounded), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'subscribed gallery hides lock overlays and shows active Pro strip',
    (tester) async {
      await tester.pumpWidget(
        wrapGallery(
          tester,
          templates: _sampleTemplates(
            currentUsage: 2,
            isSubscribed: true,
            expiry: DateTime.now().add(const Duration(days: 30)),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      expect(find.byType(LockedOverlay), findsNothing);
      expect(find.text('kuota gratis sudah habis'), findsNothing);
      expect(find.textContaining('3 template terbuka'), findsOneWidget);
      expect(find.byIcon(Icons.check_rounded), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
