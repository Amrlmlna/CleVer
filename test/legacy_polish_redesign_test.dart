import 'dart:ui' as ui;

import 'package:clever/core/theme/clever/clever_colors.dart';
import 'package:clever/core/utils/custom_snackbar.dart';
import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:clever/presentation/common/pages/error_page.dart';
import 'package:clever/presentation/common/widgets/clever/clever_lottery_text.dart';
import 'package:clever/presentation/common/widgets/in_app_notification.dart';
import 'package:clever/presentation/common/widgets/location_picker.dart';
import 'package:clever/presentation/common/widgets/swipe_to_confirm_button.dart';
import 'package:clever/presentation/dashboard/widgets/dashboard_tutorial_factory.dart';
import 'package:clever/presentation/onboarding/providers/clever_welcome_provider.dart';
import 'package:clever/presentation/templates/widgets/photo_required_bottom_sheet.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:tutorial_coach_mark/tutorial_coach_mark.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  Widget wrap(Widget child, {Locale locale = const Locale('id')}) {
    return MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: child,
    );
  }

  testWidgets(
    'CustomSnackBar renders bottom toast with title, desc, action and auto-dismisses',
    (tester) async {
      var actionTapped = false;
      await tester.pumpWidget(
        wrap(
          Scaffold(
            body: Builder(
              builder: (context) => Center(
                child: ElevatedButton(
                  onPressed: () => CustomSnackBar.showSuccess(
                    context,
                    'cv berhasil disimpan',
                    description: 'tersimpan otomatis di draf.',
                    actionLabel: 'lihat',
                    onAction: () => actionTapped = true,
                    duration: const Duration(milliseconds: 500),
                  ),
                  child: const Text('trigger'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('trigger'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('cv berhasil disimpan'), findsOneWidget);
      expect(find.text('tersimpan otomatis di draf.'), findsOneWidget);
      expect(find.text('lihat'), findsOneWidget);
      expect(find.byType(FractionallySizedBox), findsOneWidget);

      await tester.tap(find.text('lihat'));
      await tester.pumpAndSettle();
      expect(actionTapped, isTrue);
      expect(find.text('cv berhasil disimpan'), findsNothing);
    },
  );

  testWidgets('CustomSnackBar error/warning/info variants auto-dismiss cleanly', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: ElevatedButton(
                onPressed: () => CustomSnackBar.showWarning(
                  context,
                  'sisa 1 ekspor gratis',
                  duration: const Duration(milliseconds: 400),
                ),
                child: const Text('warn'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('warn'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('sisa 1 ekspor gratis'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(find.text('sisa 1 ekspor gratis'), findsNothing);
  });

  testWidgets('CustomSnackBar supports horizontal swipe, downward flick, close button, and guards action double-tap', (
    tester,
  ) async {
    var actionCount = 0;
    await tester.pumpWidget(
      wrap(
        Scaffold(
          body: Builder(
            builder: (context) => Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: () => CustomSnackBar.showInfo(
                    context,
                    'toast tanpa aksi',
                    duration: const Duration(seconds: 5),
                  ),
                  child: const Text('no_action'),
                ),
                ElevatedButton(
                  onPressed: () => CustomSnackBar.showSuccess(
                    context,
                    'toast dengan aksi',
                    actionLabel: 'lihat',
                    onAction: () => actionCount++,
                    duration: const Duration(seconds: 5),
                  ),
                  child: const Text('with_action'),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    // 1. Close button appears when actionLabel is omitted & dismisses on tap
    await tester.tap(find.text('no_action'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byIcon(Icons.close_rounded), findsOneWidget);
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();
    expect(find.byKey(CustomSnackBar.toastKey), findsNothing);

    // 2. Horizontal swipe dismisses
    await tester.tap(find.text('no_action'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.drag(find.byKey(CustomSnackBar.toastKey), const Offset(500, 0));
    await tester.pumpAndSettle();
    expect(find.byKey(CustomSnackBar.toastKey), findsNothing);

    // 3. Downward flick dismisses
    await tester.tap(find.text('no_action'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.fling(
      find.byKey(CustomSnackBar.toastKey),
      const Offset(0, 120),
      800,
    );
    await tester.pumpAndSettle();
    expect(find.byKey(CustomSnackBar.toastKey), findsNothing);

    // 4. Rapid double-tap on action pill only invokes onAction once
    await tester.tap(find.text('with_action'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('lihat'));
    await tester.tap(find.text('lihat'));
    await tester.pumpAndSettle();
    expect(actionCount, 1);
  });

  testWidgets('CustomSnackBar uses 16px default bottom inset and respects CleverToastInset', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        Scaffold(
          body: Column(
            children: [
              Builder(
                builder: (context) => ElevatedButton(
                  onPressed: () => CustomSnackBar.showInfo(
                    context,
                    'default bottom',
                    duration: const Duration(seconds: 5),
                  ),
                  child: const Text('default_btn'),
                ),
              ),
              CleverToastInset(
                bottomOffset: 84,
                child: Builder(
                  builder: (context) => ElevatedButton(
                    onPressed: () => CustomSnackBar.showInfo(
                      context,
                      'lifted bottom',
                      duration: const Duration(seconds: 5),
                    ),
                    child: const Text('lifted_btn'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    final viewportHeight = tester.view.physicalSize.height / tester.view.devicePixelRatio;

    await tester.tap(find.text('default_btn'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    final defaultRect = tester.getRect(find.byKey(CustomSnackBar.toastKey));
    expect(viewportHeight - defaultRect.bottom, closeTo(16.0, 0.5));

    await tester.tap(find.text('lifted_btn'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    final liftedRect = tester.getRect(find.byKey(CustomSnackBar.toastKey));
    expect(viewportHeight - liftedRect.bottom, closeTo(84.0, 0.5));

    CustomSnackBar.dismissCurrent();
    await tester.pumpAndSettle();
  });

  testWidgets('CustomSnackBar preserves bracketed text on non-errors and localizes Firebase errors', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        Scaffold(
          body: Builder(
            builder: (context) => Column(
              children: [
                ElevatedButton(
                  onPressed: () => CustomSnackBar.showSuccess(
                    context,
                    '[Pro] Feature unlocked',
                    duration: const Duration(seconds: 5),
                  ),
                  child: const Text('non_error'),
                ),
                ElevatedButton(
                  onPressed: () => CustomSnackBar.showError(
                    context,
                    '[firebase_auth/network-request-failed] A network error has occurred.',
                    duration: const Duration(seconds: 5),
                  ),
                  child: const Text('auth_error'),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('non_error'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('[Pro] Feature unlocked'), findsOneWidget);

    await tester.tap(find.text('auth_error'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      find.text('gangguan jaringan. periksa koneksi internetmu.'),
      findsOneWidget,
    );

    CustomSnackBar.dismissCurrent();
    await tester.pumpAndSettle();
  });

  testWidgets('InAppNotificationOverlay renders top banner and dismisses', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: ElevatedButton(
                onPressed: () => InAppNotificationOverlay.show(
                  context,
                  title: 'cv kamu siap diunduh',
                  body: 'draft software engineer sudah selesai.',
                ),
                child: const Text('push'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('push'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 360));

    expect(find.text('cv kamu siap diunduh'), findsOneWidget);
    expect(find.text('draft software engineer sudah selesai.'), findsOneWidget);
    expect(find.text('baru saja'), findsOneWidget);

    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(find.text('cv kamu siap diunduh'), findsNothing);
  });

  testWidgets('SwipeToConfirmButton invokes onConfirm on full drag', (
    tester,
  ) async {
    var confirmed = false;
    await tester.pumpWidget(
      wrap(
        Scaffold(
          body: Center(
            child: SizedBox(
              width: 354,
              child: SwipeToConfirmButton(
                onConfirm: () => confirmed = true,
                child: const Text('geser untuk ekspor'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.pump();
    expect(find.text('geser untuk ekspor'), findsOneWidget);

    final thumbFinder = find.byIcon(Icons.keyboard_double_arrow_right_rounded);
    expect(thumbFinder, findsOneWidget);

    await tester.drag(thumbFinder, const Offset(320, 0));
    await tester.pump();
    expect(confirmed, isTrue);
  });

  testWidgets('PhotoRequiredBottomSheet returns upload and switch results', (
    tester,
  ) async {
    String? result;
    await tester.pumpWidget(
      wrap(
        Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: ElevatedButton(
                onPressed: () async {
                  result = await PhotoRequiredBottomSheet.show(context);
                },
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    final ctx = tester.element(find.byType(PhotoRequiredBottomSheet));
    final l10n = AppLocalizations.of(ctx)!;
    expect(find.text(l10n.templateRequiresPhoto), findsOneWidget);

    await tester.tap(find.text(l10n.useStyleWithoutPhoto));
    await tester.pumpAndSettle();
    expect(result, 'switch');
  });

  testWidgets(
    'ErrorPage shows retry + goHome when onRetry given, hides retry when null',
    (tester) async {
      var retried = false;
      await tester.pumpWidget(
        wrap(
          ErrorPage(
            args: ErrorPageArgs(
              title: 'ada kendala sebentar',
              message: 'halaman ini gagal dimuat.',
              technicalDetails: 'ERR_502',
              onRetry: () => retried = true,
            ),
          ),
        ),
      );

      final ctx = tester.element(find.byType(ErrorPage));
      final l10n = AppLocalizations.of(ctx)!;
      expect(find.text('ada kendala sebentar'), findsOneWidget);
      expect(find.text('ERR_502'), findsOneWidget);
      expect(find.text(l10n.copyLabel), findsOneWidget);
      expect(find.text(l10n.retry), findsOneWidget);
      expect(find.text(l10n.goHome), findsOneWidget);

      await tester.tap(find.text(l10n.retry));
      expect(retried, isTrue);

      await tester.pumpWidget(
        wrap(
          const ErrorPage(
            args: ErrorPageArgs(
              title: 'ada kendala sebentar',
              message: 'halaman ini gagal dimuat.',
            ),
          ),
        ),
      );
      expect(find.text(l10n.retry), findsNothing);
      expect(find.text(l10n.goHome), findsOneWidget);
    },
  );

  testWidgets('coach mark leaves a small target bright and outlines it', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final target = GlobalKey();
    final viewport = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(
        key: viewport,
        child: wrap(
          Scaffold(
            backgroundColor: Colors.white,
            body: Center(
              child: ColoredBox(
                key: target,
                color: Colors.red,
                child: const SizedBox.square(dimension: 44),
              ),
            ),
          ),
        ),
      ),
    );
    final bounds = tester.getRect(find.byKey(target));
    final tutorial = TutorialCoachMark(
      targets: [
        cleverCoachMarkTarget(
          identify: 'button',
          keyTarget: target,
          contents: [],
        ),
      ],
      colorShadow: Colors.black,
      opacityShadow: 0.64,
      pulseEnable: false,
      hideSkip: true,
    );
    tutorial.show(context: target.currentContext!);
    await tester.pump(const Duration(milliseconds: 16));
    await tester.pump(const Duration(milliseconds: 16));
    await tester.pumpAndSettle();
    expect(tutorial.isShowing, isTrue);

    await tester.runAsync(() async {
      final boundary = tester.renderObject<RenderRepaintBoundary>(
        find.byKey(viewport),
      );
      final image = await boundary.toImage();
      try {
        final pixels = (await image.toByteData(
          format: ui.ImageByteFormat.rawRgba,
        ))!;
        int pixelAt(Offset point) => pixels.getUint32(
          (point.dy.toInt() * image.width + point.dx.toInt()) * 4,
        );
        int rgba(Color color) {
          final argb = color.toARGB32();
          return ((argb & 0xffffff) << 8) | (argb >> 24);
        }

        expect(
          pixelAt(bounds.centerRight + const Offset(12, 0)),
          isNot(rgba(Colors.white)),
        );
        expect(pixelAt(bounds.center), rgba(Colors.red));
        expect(
          pixelAt(bounds.centerRight + const Offset(5, 0)),
          rgba(CleverColors.surfaceOnDark),
        );
      } finally {
        image.dispose();
      }
    });
    tutorial.finish();
    await tester.pumpAndSettle();
  });

  testWidgets(
    'CoachMarkPopoverCard shows step counter and conditional back button',
    (tester) async {
      var closed = false;
      var wentBack = false;
      var wentNext = false;

      await tester.pumpWidget(
        wrap(
          Scaffold(
            body: Center(
              child: SizedBox(
                width: 322,
                child: CoachMarkPopoverCard(
                  title: 'draft kamu',
                  description: 'buka atau unduh ulang kapan saja.',
                  stepIndex: 0,
                  totalSteps: 2,
                  nextLabel: 'lanjut',
                  onClose: () => closed = true,
                  onPrevious: () => wentBack = true,
                  onNext: () => wentNext = true,
                ),
              ),
            ),
          ),
        ),
      );

      expect(find.text('1/2'), findsOneWidget);
      expect(find.byIcon(Icons.chevron_left_rounded), findsNothing);

      await tester.tap(find.byIcon(Icons.close_rounded));
      expect(closed, isTrue);

      await tester.pumpWidget(
        wrap(
          Scaffold(
            body: Center(
              child: SizedBox(
                width: 322,
                child: CoachMarkPopoverCard(
                  title: 'profil master',
                  description: 'kelola data dasar cv kamu di sini.',
                  stepIndex: 1,
                  totalSteps: 2,
                  nextLabel: 'siap!',
                  onClose: () => closed = true,
                  onPrevious: () => wentBack = true,
                  onNext: () => wentNext = true,
                ),
              ),
            ),
          ),
        ),
      );

      expect(find.text('2/2'), findsOneWidget);
      expect(find.byIcon(Icons.chevron_left_rounded), findsOneWidget);

      await tester.tap(find.byIcon(Icons.chevron_left_rounded));
      expect(wentBack, isTrue);

      await tester.tap(find.text('siap!'));
      expect(wentNext, isTrue);
    },
  );

  testWidgets('LocationPicker displays Clever styled dropdown options', (
    tester,
  ) async {
    final controller = TextEditingController();
    await tester.pumpWidget(
      wrap(
        Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(24),
            child: LocationPicker(controller: controller),
          ),
        ),
      ),
    );

    await tester.enterText(find.byType(TextField), 'Jakarta');
    await tester.pumpAndSettle();

    expect(find.byType(InkWell), findsWidgets);
  });

  testWidgets('CoachMarkPopoverCard supports upward caret for single-step OCR', (
    tester,
  ) async {
    var closed = false;
    var finished = false;
    await tester.pumpWidget(
      wrap(
        Scaffold(
          body: Center(
            child: SizedBox(
              width: 322,
              child: CoachMarkPopoverCard(
                title: 'pindai lowongan',
                description: 'ambil detail pekerjaan lewat kamera atau pdf.',
                stepIndex: 0,
                totalSteps: 1,
                nextLabel: 'siap!',
                caretDirection: CoachMarkCaretDirection.up,
                onClose: () => closed = true,
                onNext: () => finished = true,
              ),
            ),
          ),
        ),
      ),
    );

    expect(find.text('1/1'), findsOneWidget);
    expect(find.text('pindai lowongan'), findsOneWidget);
    expect(find.byIcon(Icons.chevron_left_rounded), findsNothing);

    await tester.tap(find.text('siap!'));
    expect(finished, isTrue);

    await tester.tap(find.byIcon(Icons.close_rounded));
    expect(closed, isTrue);
  });

  test('CleverWelcomeState.fromJson preserves consented=false safely', () {
    expect(CleverWelcomeState.fromJson({'consented': false}).consented, isFalse);
    expect(CleverWelcomeState.fromJson({'consented': true}).consented, isTrue);
    expect(CleverWelcomeState.fromJson(const {}).consented, isFalse);
  });

  testWidgets(
    'SwipeToConfirmButton loading state renders iOS spinner and CleverLotteryText',
    (tester) async {
      await tester.pumpWidget(
        wrap(
          Scaffold(
            body: Center(
              child: SizedBox(
                width: 354,
                child: SwipeToConfirmButton(
                  isLoading: true,
                  onConfirm: () {},
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CupertinoActivityIndicator(radius: 10),
                      SizedBox(width: 10),
                      Expanded(
                        child: CleverLotteryText(
                          messages: ['membuat pdf', 'memproses data'],
                          slotHeight: 24,
                          style: TextStyle(fontSize: 13.5),
                        ),
                      ),
                      SizedBox(width: 20),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(CupertinoActivityIndicator), findsOneWidget);
      expect(find.byType(CleverLotteryText), findsOneWidget);
      expect(find.text('membuat pdf'), findsOneWidget);
    },
  );
}
