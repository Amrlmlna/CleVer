import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:clever/presentation/common/widgets/clever/clever_loading_screen.dart';

void main() {
  testWidgets('CleverLoadingScreen exposes the pipeline messages', (
    WidgetTester tester,
  ) async {
    // Semantics are needed for the message assertion below.
    final semantics = tester.ensureSemantics();

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const CleverLoadingScreen(
          messages: ['Loading data...', 'Processing data...'],
        ),
      ),
    );

    // The messages type out (TypewriterText); let the first one finish
    // typing. The widget always exposes the full target string through its
    // Semantics label regardless of the typing progress.
    await tester.pump(const Duration(seconds: 2));

    expect(find.bySemanticsLabel('Loading data...'), findsOneWidget);

    semantics.dispose();
  });

  testWidgets('CleverLoadingScreen hides batal when uncancellable', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const CleverLoadingScreen(
          messages: ['Loading data...'],
          showBatal: false,
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 2));

    // No batal affordance on an uncancellable operation.
    expect(find.text('batal'), findsNothing);
    expect(find.text('cancel'), findsNothing);
  });
}
