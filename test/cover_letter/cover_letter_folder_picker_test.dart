import 'package:clever/domain/entities/completed_cv.dart';
import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:clever/presentation/cover_letter/widgets/cover_letter_folder_picker_sheet.dart';
import 'package:clever/presentation/drafts/providers/workspace_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

WorkspaceFolder _folder(String key, String title, String company, String tpl) {
  return WorkspaceFolder(key, title, company)
    ..pdfs.add(
      CompletedCV(
        id: 'pdf-$key',
        jobTitle: title,
        company: company,
        templateId: tpl,
        pdfPath: '/tmp/$key.pdf',
        generatedAt: DateTime(2026, 12, 1),
      ),
    );
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  final folders = [
    _folder('f1', 'Software Engineer', 'PT Telkom Indonesia', 'bumn'),
    _folder('f2', 'Product Designer', 'Gojek', 'ats'),
    _folder('f3', 'Data Analyst', 'Bank Mandiri', 'banking_odp'),
    _folder('f4', 'Management Trainee', 'Pertamina', 'bumn'),
  ];

  Future<CoverLetterFolderPickResult?> openAndInteract(
    WidgetTester tester,
    Future<void> Function(WidgetTester) act,
  ) async {
    CoverLetterFolderPickResult? result;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('id'),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                result = await showCoverLetterFolderPickerSheet(
                  context,
                  folders: folders,
                  selectedFolderKey: 'f1',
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
    await act(tester);
    await tester.pumpAndSettle();
    return result;
  }

  testWidgets('searches folders and confirms selected folder', (tester) async {
    final result = await openAndInteract(tester, (tester) async {
      expect(find.text('pilih folder cv'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'gojek');
      await tester.pumpAndSettle();

      expect(find.text('Product Designer'), findsOneWidget);
      expect(find.text('Software Engineer'), findsNothing);

      await tester.tap(find.text('Product Designer'));
      await tester.pump();
      await tester.tap(find.text('pakai folder ini'));
    });

    expect(result?.isManual, isFalse);
    expect(result?.folder?.key, 'f2');
    expect(tester.takeException(), isNull);
  });

  testWidgets('returns manual result when tapping manual entry row', (
    tester,
  ) async {
    final result = await openAndInteract(tester, (tester) async {
      await tester.tap(find.text('tulis manual untuk lowongan baru'));
    });

    expect(result?.isManual, isTrue);
    expect(result?.folder, isNull);
    expect(tester.takeException(), isNull);
  });
}
