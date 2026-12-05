import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/clever/clever_theme.dart';
import 'core/router/app_router.dart';
import 'data/utils/data_error_mapper.dart';
import 'presentation/common/widgets/clever/clever_offline_screen.dart';
import 'presentation/common/widgets/clever/clever_splash_screen.dart';

import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'presentation/onboarding/providers/onboarding_provider.dart';
import 'presentation/profile/providers/profile_provider.dart';
import 'domain/entities/user_profile.dart';
import 'presentation/profile/providers/profile_sync_provider.dart';
import 'presentation/drafts/providers/draft_sync_provider.dart';
import 'presentation/drafts/providers/completed_cv_sync_provider.dart';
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
  ErrorWidget.builder = (details) {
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

    // No localizations in scope — nothing copy-safe to add beyond the art.
    if (l10n == null) return const SizedBox.shrink();

    final error = details.exception;
    final isNetwork = error is DataError &&
        const {'network_error', 'timeout', 'server_unreachable'}.contains(
          error.code,
        );

    final screen = CleverOfflineScreen(
      title: isNetwork ? l10n.offlineTitle : l10n.errorGeneric,
      message: isNetwork ? l10n.offlineMessage : l10n.errorRetryHint,
      onRetry: errorContext == null
          ? null
          : () => RestartWidget.restart(errorContext),
    );

    if (!kDebugMode) return screen;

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
  };
}

class _BootstrapResult {
  const _BootstrapResult({
    required this.onboardingCompleted,
    required this.initialProfile,
  });

  final bool onboardingCompleted;
  final UserProfile? initialProfile;
}

class CleverApp extends StatefulWidget {
  const CleverApp({super.key});

  @override
  State<CleverApp> createState() => _CleverAppState();
}

class _CleverAppState extends State<CleverApp> {
  _BootstrapResult? _bootstrap;
  bool _bootstrapping = false;

  @override
  void initState() {
    super.initState();
    PaintingBinding.instance.imageCache.maximumSizeBytes = 150 * 1024 * 1024;
  }

  Future<void> _startBootstrapOnce() async {
    if (_bootstrapping || _bootstrap != null) return;
    _bootstrapping = true;

    try {
      await dotenv.load(fileName: '.env');
    } catch (e) {
      debugPrint('Error loading .env: $e');
    }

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

    bool onboardingCompleted = false;
    UserProfile? initialProfile;
    try {
      final prefs = await SharedPreferences.getInstance();
      onboardingCompleted = prefs.getBool('onboarding_completed') ?? false;
      final profileJson = prefs.getString('master_profile_data');
      if (profileJson != null) {
        initialProfile = UserProfile.fromJson(jsonDecode(profileJson));
      }
    } catch (e) {
      debugPrint('Error loading bootstrap preferences: $e');
    }

    if (!mounted) return;
    setState(() {
      _bootstrap = _BootstrapResult(
        onboardingCompleted: onboardingCompleted,
        initialProfile: initialProfile,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final bootstrap = _bootstrap;
    if (bootstrap == null) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: CleverTheme.lightTheme,
        home: CleverSplashScreen(onAnimationComplete: _startBootstrapOnce),
      );
    }

    return ProviderScope(
      overrides: [
        onboardingProvider.overrideWith((ref) {
          return OnboardingNotifier(
            initialState: bootstrap.onboardingCompleted,
          );
        }),
        masterProfileProvider.overrideWith((ref) {
          return MasterProfileNotifier(initialState: bootstrap.initialProfile);
        }),
      ],
      child: const MyApp(),
    );
  }
}

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(profileSyncProvider).init();
      ref.read(draftSyncProvider).init();
      ref.read(completedCVSyncProvider).init();
      ref.read(localeNotifierProvider.notifier).init();
      ref.read(paymentSyncProvider).init();
      _initBackgroundServices();
    });
  }

  Future<void> _initBackgroundServices() async {
    try {
      await PaymentService.init();
      await adService.init();
      await NotificationService.init();
      await NotificationService.requestPermissions();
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

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final l10n = AppLocalizations.of(context);
      if (l10n != null) {
        NotificationService.updateChannelLocalization(
          cvChannelName: l10n.notificationChannelCVTitle,
          cvChannelDesc: l10n.notificationChannelCVDesc,
          generalChannelName: l10n.notificationChannelGeneralTitle,
          generalChannelDesc: l10n.notificationChannelGeneralDesc,
        );
      }
    });

    return MaterialApp.router(
      title: 'CV Master',
      debugShowCheckedModeBanner: false,
      theme: CleverTheme.lightTheme,
      themeMode: ThemeMode.light,
      routerConfig: router,
      builder: (context, child) =>
          ConnectivityGate(child: child ?? const SizedBox.shrink()),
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
