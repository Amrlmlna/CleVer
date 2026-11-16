import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:clever/presentation/common/widgets/app_loading_screen.dart';

void main() {
  testWidgets('AppLoadingScreen shows badge and loading messages', (
    WidgetTester tester,
  ) async {
    // Semantics are needed for the message assertion below.
    final semantics = tester.ensureSemantics();

    // Build AppLoadingScreen inside MaterialApp.
    await tester.pumpWidget(
      const MaterialApp(
        home: AppLoadingScreen(
          badge: 'TESTING BADGE',
          messages: ['Loading data...', 'Processing data...'],
        ),
      ),
    );

    // Verify that the badge is displayed.
    expect(find.text('TESTING BADGE'), findsOneWidget);

    // The messages now type out (TypewriterText); let the first one finish
    // typing. The widget always exposes the full target string through its
    // Semantics label regardless of the typing progress.
    await tester.pump(const Duration(seconds: 2));

    // Verify that the first loading message is displayed.
    expect(find.bySemanticsLabel('Loading data...'), findsOneWidget);

    semantics.dispose();
  });
}
