import 'package:clever/data/datasources/local_cover_letter_datasource.dart';
import 'package:clever/domain/entities/completed_cv.dart';
import 'package:clever/domain/entities/cover_letter.dart';
import 'package:clever/domain/entities/cv_data.dart';
import 'package:clever/domain/entities/user_profile.dart';
import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:clever/presentation/cover_letter/pages/cover_letter_editor_page.dart';
import 'package:clever/presentation/cover_letter/pages/cover_letter_preview_page.dart';
import 'package:clever/presentation/cover_letter/pages/cover_letter_setup_page.dart';
import 'package:clever/presentation/cover_letter/providers/cover_letter_provider.dart';
import 'package:clever/presentation/drafts/providers/application_library_provider.dart';
import 'package:clever/presentation/drafts/providers/completed_cv_provider.dart';
import 'package:clever/presentation/drafts/providers/draft_provider.dart';
import 'package:clever/presentation/drafts/providers/workspace_provider.dart';
import 'package:clever/presentation/profile/providers/profile_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

CoverLetter _makeLetter({
  String id = 'cl-1',
  String? sourceDraftId = 'draft-1',
  String jobTitle = 'Product Designer',
  String? company = 'Gojek',
  DateTime? updatedAt,
}) {
  final ts = updatedAt ?? DateTime(2026, 12, 22, 10);
  return CoverLetter(
    id: id,
    sourceDraftId: sourceDraftId,
    jobTitle: jobTitle,
    company: company,
    recipientName: 'Tim Rekrutmen',
    tone: CoverLetterTone.warm,
    length: CoverLetterLength.standard,
    locale: 'id',
    templateId: 'teal',
    subject: 'Lamaran Pekerjaan – Product Designer – Budi',
    salutation: 'Yth. Tim Rekrutmen Gojek,',
    opening: 'Saya antusias melamar posisi Product Designer di Gojek.',
    bodyParagraphs: const [
      'Saya memimpin redesign alur checkout yang meningkatkan konversi 18%.',
    ],
    closing: 'Terima kasih atas pertimbangannya.',
    signOff: 'Hormat saya,',
    highlightsUsed: const ['Redesign checkout'],
    createdAt: ts,
    updatedAt: ts,
  );
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Widget wrapWidget(Widget child, {List<Override> overrides = const []}) {
    return ProviderScope(
      overrides: [
        draftsProvider.overrideWith(() => _FakeDraftsNotifier(const [])),
        completedCVProvider.overrideWith(() => _FakeCompletedCVNotifier()),
        applicationLibraryProvider.overrideWith(
          () => _FakeApplicationLibraryNotifier(),
        ),
        coverLettersProvider.overrideWith(
          () => _FakeCoverLettersNotifier(const []),
        ),
        masterProfileProvider.overrideWith(
          (_) => MasterProfileNotifier(
            initialState: const UserProfile(
              fullName: 'Budi Santoso',
              email: 'budi@example.com',
              phoneNumber: '08123456789',
              location: 'Jakarta',
            ),
          ),
        ),
        ...overrides,
      ],
      child: MaterialApp(
        locale: const Locale('id'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: child,
      ),
    );
  }

  group('CoverLetter entity', () {
    test('round-trips JSON and formats plain text cleanly', () {
      final original = _makeLetter();
      final decoded = CoverLetter.fromJson(original.toJson());

      expect(decoded, equals(original));
      expect(decoded.wordCount, greaterThan(15));
      expect(decoded.hasExportedPdf, isFalse);

      final text = decoded.toPlainText(senderName: 'Budi Santoso');
      expect(text, contains('Lamaran Pekerjaan'));
      expect(text, contains('Yth. Tim Rekrutmen Gojek,'));
      expect(text, contains('Budi Santoso'));

      final emailBody = decoded.toPlainText(
        senderName: 'Budi Santoso',
        includeSubject: false,
      );
      expect(emailBody, isNot(contains('Lamaran Pekerjaan')));
    });
  });

  group('LocalCoverLetterDataSource', () {
    test('persists, sorts newest-first, deletes, and clears all', () async {
      final ds = LocalCoverLetterDataSource();
      final older = _makeLetter(id: 'cl-old', updatedAt: DateTime(2026, 12, 1));
      final newer = _makeLetter(
        id: 'cl-new',
        updatedAt: DateTime(2026, 12, 22),
      );

      await ds.saveCoverLetter(older);
      await ds.saveCoverLetter(newer);

      final list = await ds.getCoverLetters();
      expect(list.map((e) => e.id), ['cl-new', 'cl-old']);

      await ds.deleteCoverLetter('cl-new');
      expect((await ds.getCoverLetters()).map((e) => e.id), ['cl-old']);

      await ds.clearAll();
      expect(await ds.getCoverLetters(), isEmpty);
    });
  });

  group('workspaceProvider cover letter linking', () {
    test('groups linked cover letters into their matching application folder', () async {
      final draft = CVData(
        id: 'draft-1',
        userProfile: const UserProfile(fullName: 'Budi', email: 'budi@a.com'),
        summary: 'Product designer',
        styleId: 'teal',
        createdAt: DateTime(2026, 12, 20),
        jobTitle: 'Product Designer',
        company: 'Gojek',
        jobDescription: 'Design mobile apps',
      );
      final linked = _makeLetter(id: 'cl-linked', sourceDraftId: 'draft-1');
      final standalone = _makeLetter(
        id: 'cl-alone',
        sourceDraftId: null,
        jobTitle: 'Backend Engineer',
        company: 'Tokopedia',
      );

      final container = ProviderContainer(
        overrides: [
          draftsProvider.overrideWith(() => _FakeDraftsNotifier([draft])),
          completedCVProvider.overrideWith(() => _FakeCompletedCVNotifier()),
          applicationLibraryProvider.overrideWith(
            () => _FakeApplicationLibraryNotifier(),
          ),
          coverLettersProvider.overrideWith(
            () => _FakeCoverLettersNotifier([linked, standalone]),
          ),
        ],
      );
      addTearDown(container.dispose);

      await container.read(draftsProvider.future);
      await container.read(completedCVProvider.future);
      await container.read(applicationLibraryProvider.future);
      await container.read(coverLettersProvider.future);

      final snapshot = container.read(workspaceProvider);
      expect(snapshot.folders.length, 1);
      expect(snapshot.folders.first.coverLetters.map((e) => e.id), [
        'cl-linked',
      ]);
      expect(snapshot.standaloneLetters.map((e) => e.id), ['cl-alone']);
    });
  });

  group('Cover Letter pages widget regressions', () {
    testWidgets(
      'CoverLetterPreviewPage renders all 5 templates including Teal without BoxDecoration assertion and shows back arrow',
      (tester) async {
        tester.view.physicalSize = const Size(430, 932);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final letter = _makeLetter();
        await tester.pumpWidget(
          wrapWidget(CoverLetterPreviewPage(letter: letter)),
        );
        await tester.pumpAndSettle();

        expect(find.byIcon(Icons.arrow_back_rounded), findsOneWidget);
        expect(tester.takeException(), isNull);

        for (final label in ['ATS', 'Minimalist', 'Warm', 'Executive', 'Teal']) {
          final chip = find.text(label);
          await tester.ensureVisible(chip);
          await tester.tap(chip);
          await tester.pumpAndSettle();
          expect(
            tester.takeException(),
            isNull,
            reason: 'Rendering template "$label" threw an exception',
          );
        }
      },
    );

    testWidgets(
      'CoverLetterSetupPage and CoverLetterEditorPage both render header back arrow',
      (tester) async {
        tester.view.physicalSize = const Size(430, 932);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(wrapWidget(const CoverLetterSetupPage()));
        await tester.pumpAndSettle();
        expect(find.byIcon(Icons.arrow_back_rounded), findsOneWidget);
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(
          wrapWidget(CoverLetterEditorPage(letter: _makeLetter())),
        );
        await tester.pumpAndSettle();
        expect(find.byIcon(Icons.arrow_back_rounded), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  });
}

class _FakeDraftsNotifier extends DraftsNotifier {
  _FakeDraftsNotifier(this._items);
  final List<CVData> _items;
  @override
  Future<List<CVData>> build() async => _items;
}

class _FakeCoverLettersNotifier extends CoverLettersNotifier {
  _FakeCoverLettersNotifier(this._items);
  final List<CoverLetter> _items;
  @override
  Future<List<CoverLetter>> build() async => _items;
}

class _FakeCompletedCVNotifier extends CompletedCVNotifier {
  @override
  Future<List<CompletedCV>> build() async => const [];
}

class _FakeApplicationLibraryNotifier extends ApplicationLibraryNotifier {
  @override
  Future<ApplicationLibrary> build() async =>
      const ApplicationLibrary([], []);
}
