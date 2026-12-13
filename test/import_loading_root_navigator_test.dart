import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:clever/presentation/common/widgets/clever/clever_import_loading_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _buildShellApp({required ValueSetter<BuildContext> onNestedBuild}) {
  return MaterialApp(
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      bottomNavigationBar: const SizedBox(
        key: Key('shell_bottom_nav'),
        height: 64,
        child: ColoredBox(color: Colors.black),
      ),
      body: Navigator(
        onGenerateRoute: (_) => MaterialPageRoute<void>(
          builder: (nestedContext) {
            onNestedBuild(nestedContext);
            return const SizedBox.expand(
              key: Key('nested_shell_page'),
            );
          },
        ),
      ),
    ),
  );
}

void main() {
  testWidgets(
    'CleverImportLoadingScreen.push covers shell bottom nav and dismiss restores it safely',
    (tester) async {
      late BuildContext nestedContext;

      await tester.pumpWidget(
        _buildShellApp(onNestedBuild: (ctx) => nestedContext = ctx),
      );
      await tester.pump();

      expect(
        find.byKey(const Key('shell_bottom_nav')).hitTestable(),
        findsOneWidget,
      );

      final handle = CleverImportLoadingScreen.push(
        nestedContext,
        messages: const ['reading'],
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.byType(CleverImportLoadingScreen), findsOneWidget);
      expect(
        find.byKey(const Key('shell_bottom_nav')).hitTestable(),
        findsNothing,
      );

      handle.dismiss();
      await tester.pumpAndSettle();

      expect(find.byType(CleverImportLoadingScreen), findsNothing);
      expect(
        find.byKey(const Key('shell_bottom_nav')).hitTestable(),
        findsOneWidget,
      );

      // Idempotent second dismiss must not pop the underlying route.
      handle.dismiss();
      await tester.pump();
      expect(find.byKey(const Key('nested_shell_page')), findsOneWidget);
    },
  );

  testWidgets(
    'Tapping cancel on CleverImportLoadingScreen pops root route and subsequent dismiss is a no-op',
    (tester) async {
      late BuildContext nestedContext;

      await tester.pumpWidget(
        _buildShellApp(onNestedBuild: (ctx) => nestedContext = ctx),
      );
      await tester.pump();

      final cancelLabel = AppLocalizations.of(nestedContext)!.cancel;
      final handle = CleverImportLoadingScreen.push(
        nestedContext,
        messages: const ['reading'],
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.byType(CleverImportLoadingScreen), findsOneWidget);
      expect(
        find.byKey(const Key('shell_bottom_nav')).hitTestable(),
        findsNothing,
      );

      await tester.tap(find.text(cancelLabel));
      await tester.pumpAndSettle();

      expect(find.byType(CleverImportLoadingScreen), findsNothing);
      expect(
        find.byKey(const Key('shell_bottom_nav')).hitTestable(),
        findsOneWidget,
      );

      // Subsequent dismiss after user cancelled must not pop underlying page.
      handle.dismiss();
      await tester.pump();
      expect(find.byKey(const Key('nested_shell_page')), findsOneWidget);
    },
  );
}
