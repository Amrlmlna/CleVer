import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/clever/clever_theme.dart';
import 'core/router/app_router.dart';
import 'data/utils/data_error_mapper.dart';
import 'presentation/common/widgets/clever/clever_offline_screen.dart';
import 'presentation/common/widgets/clever/clever_splash_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'presentation/onboarding/providers/onboarding_provider.dart';
import 'presentation/profile/providers/profile_provider.dart';
import 'domain/entities/user_profile.dart';
import 'presentation/profile/providers/profile_sync_provider.dart';
import 'presentation/drafts/providers/draft_sync_provider.dart';
import 'presentation/drafts/providers/completed_cv_sync_provider.dart';
import 'presentation/cover_letter/providers/cover_letter_provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'presentation/wallet/providers/payment_sync_provider.dart';
import 'package:clever/l10n/generated/app_localizations.dart';
import 'core/providers/locale_provider.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'core/services/ad_service.dart';
import 'core/services/payment_service.dart';
import 'core/services/permission_service.dart';
import 'core/services/notification_service.dart';
import 'core/services/app_update_service.dart';
import 'core/services/feedback_service.dart';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  _configureGlobalErrorWidget();
  runApp(const RestartWidget(child: CleverApp()));
}

/// Replaces Flutter's raw red-text error page: network-family failures
/// render the global offline state, anything else a generic branded
/// error — both with a last-resort full restart. Raw error text stays
/// visible below in debug builds only.
void _configureGlobalErrorWidget() {
  ErrorWidget.builder = (details) => buildGlobalErrorWidget(details);
}

@visibleForTesting
Widget buildGlobalErrorWidget(
  FlutterErrorDetails details, {
  bool isDebug = kDebugMode,
}) {
  // FlutterErrorDetails.context is a DiagnosticsNode wrapping the
  // failing element; unwrap it for localization / restart lookups.
  final rawContext = details.context?.value;
  final errorContext = rawContext is Element ? rawContext : null;
  AppLocalizations? l10n;
  if (errorContext != null) {
    try {
      l10n = AppLocalizations.of(errorContext);
    } catch (_) {
      l10n = null;
    }
  }

  // No localizations in scope — keep raw error visible in debug builds so
  // root/early build crashes are never silently swallowed as a blank screen.
  if (l10n == null) {
    if (!isDebug) return const SizedBox.shrink();
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Container(
        color: Colors.black,
        padding: const EdgeInsets.all(16),
        alignment: Alignment.center,
        child: Text(
          details.exception.toString(),
          style: const TextStyle(color: Colors.red, fontSize: 12),
          maxLines: 10,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }

  final error = details.exception;
  final isNetwork =
      error is DataError &&
      const {
        'network_error',
        'timeout',
        'server_unreachable',
      }.contains(error.code);

  final screen = CleverOfflineScreen(
    title: isNetwork ? l10n.offlineTitle : l10n.errorGeneric,
    message: isNetwork ? l10n.offlineMessage : l10n.errorRetryHint,
    onRetry: errorContext == null
        ? null
        : () => RestartWidget.restart(errorContext),
  );

  if (!isDebug) return screen;

  // Developers keep the real error: raw details under the branded page.
  return Column(
    children: [
      Expanded(child: screen),
      Container(
        color: Colors.black,
        padding: const EdgeInsets.all(8),
        child: Text(
          details.exception.toString(),
          style: const TextStyle(color: Colors.red, fontSize: 10),
          maxLines: 6,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    ],
  );
}

class _BootstrapResult {
  const _BootstrapResult({
    required this.onboardingCompleted,
    required this.initialProfile,
    required this.initialLocale,
  });

  final bool onboardingCompleted;
  final UserProfile? initialProfile;
  final Locale? initialLocale;
}

class CleverApp extends StatefulWidget {
  const CleverApp({super.key});

  @override
  State<CleverApp> createState() => _CleverAppState();
}

class _CleverAppState extends State<CleverApp> {
  _BootstrapResult? _bootstrap;
  bool _bootstrapping = false;
  bool _animationDone = false;
  bool _mountApp = false;
  bool _fadeSplash = false;
  bool _splashDismissed = false;

  @override
  void initState() {
    super.initState();
    PaintingBinding.instance.imageCache.maximumSizeBytes = 150 * 1024 * 1024;
    // Kick off bootstrap after the first splash frame is scheduled so .env,
    // Firebase, and SharedPreferences run concurrently with the Lottie playback.
    WidgetsBinding.instance.addPostFrameCallback((_) => _runBootstrap());
  }

  Future<void> _runBootstrap() async {
    if (_bootstrapping || _bootstrap != null || !mounted) return;
    _bootstrapping = true;

    bool onboardingCompleted = false;
    UserProfile? initialProfile;
    Locale? initialLocale;

    await Future.wait([
      () async {
        try {
          await dotenv.load(fileName: '.env');
        } catch (e) {
          debugPrint('Error loading .env: $e');
        }
      }(),
      () async {
        try {
          if (Firebase.apps.isEmpty) {
            await Firebase.initializeApp();
          }
          FirebaseMessaging.onBackgroundMessage(
            NotificationService.firebaseMessagingBackgroundHandler,
          );
        } catch (e) {
          debugPrint('Error initializing Firebase: $e');
        }
      }(),
      () async {
        try {
          final prefs = await SharedPreferences.getInstance();
          onboardingCompleted = prefs.getBool('onboarding_completed') ?? false;
          final profileJson = prefs.getString('master_profile_data');
          if (profileJson != null) {
            initialProfile = UserProfile.fromJson(jsonDecode(profileJson));
          }
          final savedLocaleCode = prefs.getString('language_code');
          if (savedLocaleCode != null && savedLocaleCode.isNotEmpty) {
            initialLocale = Locale(savedLocaleCode);
          }
          CleverFeedback.hydrateSoundEnabled(
            prefs.getBool(CleverFeedback.prefsKey) ?? true,
          );
        } catch (e) {
          debugPrint('Error loading bootstrap preferences: $e');
        }
      }(),
    ]);

    if (!mounted) return;
    _bootstrap = _BootstrapResult(
      onboardingCompleted: onboardingCompleted,
      initialProfile: initialProfile,
      initialLocale: initialLocale,
    );
    _maybeRevealApp();
  }

  void _onSplashAnimationComplete() {
    _animationDone = true;
    _maybeRevealApp();
  }

  void _maybeRevealApp() {
    if (!_animationDone || _bootstrap == null || _mountApp || !mounted) {
      return;
    }
    setState(() => _mountApp = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        setState(() => _fadeSplash = true);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final bootstrap = _bootstrap;

    return MediaQuery.fromView(
      view: View.of(context),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (_mountApp && bootstrap != null)
              ProviderScope(
                key: const ValueKey('app_root'),
                overrides: [
                  onboardingProvider.overrideWith((ref) {
                    return OnboardingNotifier(
                      initialState: bootstrap.onboardingCompleted,
                    );
                  }),
                  masterProfileProvider.overrideWith((ref) {
                    return MasterProfileNotifier(
                      initialState: bootstrap.initialProfile,
                    );
                  }),
                  if (bootstrap.initialLocale != null)
                    localeNotifierProvider.overrideWith(
                      (_) => LocaleNotifier(
                        initialLocale: bootstrap.initialLocale,
                      ),
                    ),
                ],
                child: const MyApp(),
              ),
            if (!_splashDismissed)
              CleverSplashScreen(
                fadeOut: _fadeSplash,
                onAnimationComplete: _onSplashAnimationComplete,
                onDismissed: () {
                  if (mounted) {
                    setState(() => _splashDismissed = true);
                  }
                },
              ),
          ],
        ),
      ),
    );
  }
}

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> {
  Timer? _bgServicesTimer;
  String? _lastLocalizedChannelLang;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(profileSyncProvider).init();
      ref.read(draftSyncProvider).init();
      ref.read(completedCVSyncProvider).init();
      ref.read(coverLetterSyncProvider).init();
      ref.read(localeNotifierProvider.notifier).init();
      precacheImage(
        ResizeImage(
          const AssetImage('assets/images/home/header_doodle_blob.png'),
          width: 516,
        ),
        context,
      );
      precacheImage(
        ResizeImage(
          const AssetImage('assets/images/home/header_doodle_sketch.png'),
          width: 672,
        ),
        context,
      );
      precacheImage(
        ResizeImage(
          const AssetImage('assets/images/home/cv-paper.png'),
          width: 320,
        ),
        context,
      );
      precacheImage(
        ResizeImage(
          const AssetImage('assets/images/home/sticker-paperclip.png'),
          width: 180,
        ),
        context,
      );
      precacheImage(
        ResizeImage(
          const AssetImage('assets/images/home/send.png'),
          width: 320,
        ),
        context,
      );
      precacheImage(
        ResizeImage(
          const AssetImage('assets/images/home/sticker-pencil.png'),
          width: 180,
        ),
        context,
      );
      // Defer heavy third-party SDK init (RevenueCat, AdMob, Notifications)
      // until after HomePage has completed its reveal transition.
      _bgServicesTimer = Timer(
        const Duration(milliseconds: 600),
        _initBackgroundServices,
      );
    });
  }

  @override
  void dispose() {
    _bgServicesTimer?.cancel();
    super.dispose();
  }

  Future<void> _initBackgroundServices() async {
    try {
      await PaymentService.init();
      if (mounted) {
        ref.read(paymentSyncProvider).init();
      }
      await adService.init();
      await NotificationService.init();
      PermissionService.requestAllPermissions();
      AppUpdateService().checkForUpdate();
    } catch (e) {
      debugPrint('Error initializing background services: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);
    final locale = ref.watch(localeNotifierProvider);

    return MaterialApp.router(
      title: 'CV Master',
      debugShowCheckedModeBanner: false,
      theme: CleverTheme.lightTheme,
      themeMode: ThemeMode.light,
      routerConfig: router,
      builder: (context, child) {
        final l10n = AppLocalizations.of(context);
        if (l10n != null && _lastLocalizedChannelLang != locale.languageCode) {
          _lastLocalizedChannelLang = locale.languageCode;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            NotificationService.updateChannelLocalization(
              cvChannelName: l10n.notificationChannelCVTitle,
              cvChannelDesc: l10n.notificationChannelCVDesc,
              generalChannelName: l10n.notificationChannelGeneralTitle,
              generalChannelDesc: l10n.notificationChannelGeneralDesc,
            );
          });
        }
        return ConnectivityGate(child: child ?? const SizedBox.shrink());
      },
      locale: locale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('en'), Locale('id')],
    );
  }
}
