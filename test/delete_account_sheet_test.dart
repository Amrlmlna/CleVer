import 'dart:convert';
import 'dart:io';

import 'package:clever/data/datasources/local_cover_letter_datasource.dart';
import 'package:clever/data/datasources/remote_cv_datasource.dart';
import 'package:clever/data/utils/data_error_mapper.dart';
import 'package:clever/domain/entities/cover_letter.dart';
import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:clever/presentation/auth/widgets/delete_account_sheet.dart';
import 'package:clever/presentation/common/widgets/clever/clever_button.dart';
import 'package:clever/presentation/common/widgets/clever/clever_text_field.dart';
import 'package:clever/presentation/cover_letter/providers/cover_letter_provider.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _wrapSheetTest({
  required Future<void> Function(BuildContext context) sheetOpener,
  Locale locale = const Locale('en'),
}) {
  return ProviderScope(
    child: MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () => sheetOpener(context),
            child: const Text('open'),
          ),
        ),
      ),
    ),
  );
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('DeleteAccountSheet', () {
    testWidgets(
      'Step 1 shows impact list, defaults keepLocalData off, and toggles subtitle',
      (tester) async {
        await tester.pumpWidget(
          _wrapSheetTest(
            sheetOpener: (context) => DeleteAccountSheet.show(
              context,
              isSubscribed: false,
              userEmail: 'alice@example.com',
              onConfirmDelete: ({
                required confirmSubscriptionLoss,
                required keepLocalData,
              }) async {},
            ),
          ),
        );

        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();

        final l10n = AppLocalizations.of(
          tester.element(find.byType(DeleteAccountSheet)),
        )!;

        expect(find.text(l10n.deleteAccountImpactTitle), findsOneWidget);
        expect(find.text(l10n.deleteAccountImpactProfile), findsOneWidget);
        expect(find.text(l10n.deleteAccountImpactDocuments), findsOneWidget);
        expect(find.text(l10n.deleteAccountImpactTracker), findsOneWidget);
        expect(find.text(l10n.keepLocalDataOffSubtitle), findsOneWidget);

        await tester.ensureVisible(find.byType(SwitchListTile));
        await tester.tap(find.byType(SwitchListTile));
        await tester.pumpAndSettle();

        expect(find.text(l10n.keepLocalDataOnSubtitle), findsOneWidget);
      },
    );

    testWidgets(
      'Subscribed Step 1 gates Next behind checkbox and triggers manage subscription',
      (tester) async {
        var manageTapped = 0;

        await tester.pumpWidget(
          _wrapSheetTest(
            sheetOpener: (context) => DeleteAccountSheet.show(
              context,
              isSubscribed: true,
              userEmail: 'pro@example.com',
              onManageSubscription: () => manageTapped++,
              onConfirmDelete: ({
                required confirmSubscriptionLoss,
                required keepLocalData,
              }) async {},
            ),
          ),
        );

        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();

        final l10n = AppLocalizations.of(
          tester.element(find.byType(DeleteAccountSheet)),
        )!;

        final nextBtn = find.widgetWithText(CleverButton, l10n.next);
        expect(tester.widget<CleverButton>(nextBtn).onTap, isNull);

        await tester.ensureVisible(
          find.text(l10n.deleteAccountManageSubscription),
        );
        await tester.tap(find.text(l10n.deleteAccountManageSubscription));
        await tester.pump();
        expect(manageTapped, 1);

        await tester.ensureVisible(find.byType(CheckboxListTile));
        await tester.tap(find.byType(CheckboxListTile));
        await tester.pumpAndSettle();

        expect(tester.widget<CleverButton>(nextBtn).onTap, isNotNull);

        await tester.tap(nextBtn);
        await tester.pumpAndSettle();

        expect(find.text(l10n.deleteAccountStep2Title), findsOneWidget);
      },
    );

    testWidgets(
      'Step 2 EN gates delete on keyword, keeps sheet open on error, and passes flags on retry',
      (tester) async {
        var attempts = 0;
        bool? confirmedSubLoss;
        bool? confirmedKeepLocal;

        await tester.pumpWidget(
          _wrapSheetTest(
            sheetOpener: (context) => DeleteAccountSheet.show(
              context,
              isSubscribed: true,
              userEmail: 'user@example.com',
              onConfirmDelete: ({
                required confirmSubscriptionLoss,
                required keepLocalData,
              }) async {
                attempts++;
                if (attempts == 1) {
                  throw DataError('Server error', code: 'server_error');
                }
                confirmedSubLoss = confirmSubscriptionLoss;
                confirmedKeepLocal = keepLocalData;
              },
            ),
          ),
        );

        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();

        final l10n = AppLocalizations.of(
          tester.element(find.byType(DeleteAccountSheet)),
        )!;

        await tester.ensureVisible(find.byType(CheckboxListTile));
        await tester.tap(find.byType(CheckboxListTile));
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(CleverButton, l10n.next));
        await tester.pumpAndSettle();

        final deleteBtn = find.widgetWithText(
          CleverButton,
          l10n.deleteAccountPermanently,
        );
        expect(tester.widget<CleverButton>(deleteBtn).onTap, isNull);

        // Wrong keyword stays disabled
        await tester.enterText(find.byType(CleverTextField), 'nope');
        await tester.pump();
        expect(tester.widget<CleverButton>(deleteBtn).onTap, isNull);

        // Case-insensitive keyword enables submit
        await tester.enterText(find.byType(CleverTextField), 'delete');
        await tester.pump();
        expect(tester.widget<CleverButton>(deleteBtn).onTap, isNotNull);

        // First attempt fails -> sheet stays open with inline error
        await tester.tap(deleteBtn);
        await tester.pumpAndSettle();

        expect(find.byType(DeleteAccountSheet), findsOneWidget);
        expect(find.text('Server error'), findsOneWidget);
        expect(attempts, 1);

        // Second attempt succeeds
        await tester.tap(deleteBtn);
        await tester.pumpAndSettle();

        expect(attempts, 2);
        expect(confirmedSubLoss, isTrue);
        expect(confirmedKeepLocal, isFalse);
        expect(find.byType(DeleteAccountSheet), findsNothing);
      },
    );

    testWidgets(
      'Step 2 ID accepts case-insensitive HAPUS keyword and triggers delete',
      (tester) async {
        var deleteCalls = 0;

        await tester.pumpWidget(
          _wrapSheetTest(
            locale: const Locale('id'),
            sheetOpener: (context) => DeleteAccountSheet.show(
              context,
              isSubscribed: false,
              userEmail: 'id@example.com',
              onConfirmDelete: ({
                required confirmSubscriptionLoss,
                required keepLocalData,
              }) async {
                deleteCalls++;
              },
            ),
          ),
        );

        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();

        final l10n = AppLocalizations.of(
          tester.element(find.byType(DeleteAccountSheet)),
        )!;

        await tester.tap(find.widgetWithText(CleverButton, l10n.next));
        await tester.pumpAndSettle();

        final deleteBtn = find.widgetWithText(
          CleverButton,
          l10n.deleteAccountPermanently,
        );
        expect(tester.widget<CleverButton>(deleteBtn).onTap, isNull);

        await tester.enterText(find.byType(CleverTextField), 'hapus');
        await tester.pump();
        expect(tester.widget<CleverButton>(deleteBtn).onTap, isNotNull);

        await tester.tap(deleteBtn);
        await tester.pumpAndSettle();

        expect(deleteCalls, 1);
        expect(find.byType(DeleteAccountSheet), findsNothing);
      },
    );
  });

  group('DataErrorMapper delete account codes', () {
    test('maps ACTIVE_SUBSCRIPTION_GUARD and invalid-credential', () {
      final subErr = DataErrorMapper.map(
        ApiException(
          400,
          responseBody: jsonEncode({'code': 'ACTIVE_SUBSCRIPTION_GUARD'}),
        ),
      );
      expect(subErr.code, 'active_subscription_guard');
      expect(subErr.statusCode, 400);

      final invalidCred = DataErrorMapper.map(
        fb.FirebaseAuthException(code: 'invalid-credential'),
      );
      expect(invalidCred.code, 'invalid-credential');
    });
  });

  group('CoverLettersNotifier.clearAllLocal', () {
    test('deletes local cover letter PDF and thumbnail files on disk', () async {
      SharedPreferences.setMockInitialValues({});
      final tempDir = await Directory.systemTemp.createTemp('cl_clear_test_');
      addTearDown(() async {
        if (await tempDir.exists()) await tempDir.delete(recursive: true);
      });

      final pdfFile = File('${tempDir.path}/letter.pdf');
      final thumbFile = File('${tempDir.path}/thumb.png');
      await pdfFile.writeAsString('pdf');
      await thumbFile.writeAsString('png');

      final localDs = LocalCoverLetterDataSource();
      final now = DateTime(2026, 12, 25);
      await localDs.saveCoverLetter(
        CoverLetter(
          id: 'cl-1',
          jobTitle: 'Backend Engineer',
          subject: 'Application',
          salutation: 'Hello',
          opening: 'Hi',
          bodyParagraphs: const ['Body'],
          closing: 'Thanks',
          signOff: 'Best',
          pdfPath: pdfFile.path,
          thumbnailPath: thumbFile.path,
          createdAt: now,
          updatedAt: now,
        ),
      );

      final container = ProviderContainer();
      addTearDown(container.dispose);

      // Build notifier so _local is initialized
      await container.read(coverLettersProvider.future);
      expect(await pdfFile.exists(), isTrue);
      expect(await thumbFile.exists(), isTrue);

      await container.read(coverLettersProvider.notifier).clearAllLocal();

      expect(await pdfFile.exists(), isFalse);
      expect(await thumbFile.exists(), isFalse);
      expect(await localDs.getCoverLetters(), isEmpty);
      expect(container.read(coverLettersProvider).valueOrNull, isEmpty);
    });
  });
}
