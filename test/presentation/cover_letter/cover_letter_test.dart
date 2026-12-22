import 'package:clever/data/datasources/local_cover_letter_datasource.dart';
import 'package:clever/domain/entities/completed_cv.dart';
import 'package:clever/domain/entities/cover_letter.dart';
import 'package:clever/domain/entities/cv_data.dart';
import 'package:clever/domain/entities/job_application.dart';
import 'package:clever/domain/entities/user_profile.dart';
import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:clever/presentation/common/widgets/clever/clever_button.dart';
import 'package:clever/presentation/cover_letter/pages/cover_letter_editor_page.dart';
import 'package:clever/presentation/cover_letter/pages/cover_letter_preview_page.dart';
import 'package:clever/presentation/cover_letter/pages/cover_letter_setup_page.dart';
import 'package:clever/presentation/cover_letter/providers/cover_letter_provider.dart';
import 'package:clever/presentation/drafts/providers/application_library_provider.dart';
import 'package:clever/presentation/drafts/providers/completed_cv_provider.dart';
import 'package:clever/presentation/drafts/providers/draft_provider.dart';
import 'package:clever/presentation/drafts/providers/workspace_provider.dart';
import 'package:clever/presentation/drafts/widgets/application_sheets.dart';
import 'package:clever/presentation/home/widgets/home_studio_cards.dart';
import 'package:clever/presentation/home/widgets/recent_cover_letter_card.dart';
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
      final original = _makeLetter().copyWith(
        thumbnailPath: '/tmp/cl-1_thumb.png',
      );
      final decoded = CoverLetter.fromJson(original.toJson());

      expect(decoded, equals(original));
      expect(decoded.thumbnailPath, '/tmp/cl-1_thumb.png');
      expect(
        original.toJson(includeLocalPath: false).containsKey('thumbnailPath'),
        isFalse,
      );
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
        expect(find.byIcon(Icons.copy_rounded), findsOneWidget);
        expect(find.byIcon(Icons.mail_outline_rounded), findsOneWidget);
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
        expect(find.byIcon(Icons.copy_rounded), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'RecentCoverLetterCard uses thumbnail frame and opens hold action sheet on long press',
      (tester) async {
        tester.view.physicalSize = const Size(430, 932);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final letter = _makeLetter();
        await tester.pumpWidget(
          wrapWidget(
            Scaffold(
              body: SizedBox(
                height: 264,
                child: RecentCoverLetterCard(letter: letter),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Product Designer'), findsOneWidget);
        expect(find.text('surat'), findsOneWidget);
        expect(tester.takeException(), isNull);

        await tester.longPress(find.byType(RecentCoverLetterCard));
        await tester.pumpAndSettle();

        expect(find.text('hapus'), findsOneWidget);
        expect(find.text('salin teks'), findsOneWidget);
        expect(find.text('kirim lewat email'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'showApplicationStatus includes reminder scheduler for pending apps and CleverButton busy renders spinner on inverse fill',
      (tester) async {
        final app = JobApplication.fromJson({
          'id': 'app-pending-1',
          'jobTitle': 'Product Designer',
          'company': 'Gojek',
          'sourceDraftId': 'draft-1',
          'submittedOn': '2026-12-20',
          'status': 'pending',
          'revision': 1,
          'pdfIds': ['pdf-1'],
        });

        await tester.pumpWidget(
          wrapWidget(
            Scaffold(
              body: Column(
                children: [
                  const CleverButton(label: 'terapkan', busy: true),
                  Consumer(
                    builder: (context, ref, _) => ElevatedButton(
                      onPressed: () => showApplicationStatus(context, ref, app),
                      child: const Text('open-status'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pump();
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        expect(tester.takeException(), isNull);

        await tester.tap(find.text('open-status'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));

        expect(find.text('Atur pengingat'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'HomeStudioCardsRow renders full buat cv and surat lamaran titles on 360px width without overflow',
      (tester) async {
        tester.view.physicalSize = const Size(360, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          wrapWidget(const Scaffold(body: Center(child: HomeStudioCardsRow()))),
        );
        await tester.pumpAndSettle();

        expect(find.text('buat cv'), findsOneWidget);
        expect(find.text('surat lamaran'), findsOneWidget);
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
