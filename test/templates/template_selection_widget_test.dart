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
      id: 'ats_clean',
      name: 'Clean ATS',
      description: 'Minimalist layout',
      thumbnailUrl: '',
      currentUsage: currentUsage,
      maxFreeGenerations: 2,
      isSubscribed: isSubscribed,
      subscriptionExpiry: expiry,
      supportsPhoto: false,
    ),
    CVTemplate(
      id: 'executive_photo',
      name: 'Executive',
      description: 'Executive profile',
      thumbnailUrl: '',
      isPremium: true,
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
    'LockedOverlay uses matte paper veil and Pro pill with zero blur or padlock',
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
      expect(find.byIcon(Icons.lock_rounded), findsNothing);
      expect(find.byIcon(Icons.lock), findsNothing);
      expect(find.text('Pro'), findsOneWidget);
    },
  );

  testWidgets(
    'unlocked gallery shows remaining free quota, selected check, and preview CTA',
    (tester) async {
      await tester.pumpWidget(
        wrapGallery(
          tester,
          templates: _sampleTemplates(currentUsage: 0, isSubscribed: false),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      expect(find.text('2 gratis'), findsOneWidget);
      expect(find.text('kuota gratis sudah habis'), findsNothing);
      expect(find.byIcon(Icons.check_rounded), findsOneWidget);
      expect(find.byType(LockedOverlay), findsNothing);
      expect(find.byIcon(Icons.star_rounded), findsNothing);
      expect(find.byType(TemplateGridItem), findsNWidgets(2));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'locked gallery renders banner, buka Pro badge, Pro pills, and fits 360x640 cleanly',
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
      expect(find.text('buka Pro'), findsNWidgets(2));
      expect(find.text('buka semua template · Pro'), findsOneWidget);
      expect(find.byType(LockedOverlay), findsNWidgets(2));
      expect(find.text('Pro'), findsNWidgets(2));
      expect(find.byType(BackdropFilter), findsNothing);
      expect(find.byIcon(Icons.lock_rounded), findsNothing);
      expect(find.byIcon(Icons.check_rounded), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'subscribed gallery hides lock overlays and displays active Pro pill',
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
      expect(find.textContaining('Pro'), findsOneWidget);
      expect(find.byIcon(Icons.check_rounded), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
