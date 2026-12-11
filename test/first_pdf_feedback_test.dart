import 'package:clever/core/services/review_service.dart';
import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:clever/presentation/home/widgets/first_pdf_feedback_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('reserves first-PDF feedback separately for each account', () async {
    expect(await ReviewService().reserveFirstPdfFeedback('first'), isTrue);
    expect(await ReviewService().reserveFirstPdfFeedback('first'), isFalse);
    expect(await ReviewService().reserveFirstPdfFeedback('second'), isTrue);
  });

  for (final action in ['yes, it helped', 'not yet', 'skip']) {
    testWidgets('the optional card resolves once when tapping $action', (
      tester,
    ) async {
      var resolved = 0;
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: FirstPdfFeedbackCard(
              attemptId: 'pdf-attempt',
              onResolved: () => resolved++,
            ),
          ),
        ),
      );

      await tester.tap(find.text(action));
      await tester.tap(find.text(action));
      expect(resolved, 1);
    });
  }
}
