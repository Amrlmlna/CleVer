import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:posthog_flutter/posthog_flutter.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../presentation/onboarding/pages/clever_get_started_page.dart';
import '../../presentation/onboarding/pages/clever_career_bank_intro_page.dart';
import '../../presentation/onboarding/providers/onboarding_provider.dart';
import '../../presentation/auth/providers/auth_state_provider.dart';
import '../../presentation/home/pages/home_page.dart';
import '../../presentation/dashboard/pages/main_wrapper_page.dart';

import '../../presentation/drafts/pages/drafts_page.dart';
import '../../presentation/profile/pages/profile_page.dart';
import '../../presentation/cv/pages/job_input_page.dart';
import '../../presentation/cv/pages/user_data_form_page.dart';
import '../../presentation/wallet/pages/transaction_history_page.dart';
import '../../presentation/templates/pages/style_selection_page.dart';
import '../../presentation/templates/pages/template_preview_page.dart';
import '../../presentation/support/pages/help_page.dart';
import '../../presentation/support/pages/feedback_page.dart';
import '../../presentation/notification/pages/notification_page.dart';
import '../../presentation/legal/data/clever_legal_doc.dart';
import '../../presentation/legal/pages/clever_legal_page.dart';
import '../../presentation/common/pages/error_page.dart';
import '../../presentation/auth/pages/clever_login_page.dart';
import '../../presentation/auth/pages/clever_signup_page.dart';
import '../../presentation/auth/pages/clever_auth_loading_page.dart';
import '../../presentation/onboarding/pages/clever_welcome_questionnaire_page.dart';
import '../../domain/entities/tailored_cv_result.dart';
import '../../domain/entities/job_input.dart';
import 'package:clever/l10n/generated/app_localizations.dart';
import 'app_routes.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

CustomTransitionPage<void> _buildPage(Widget child, GoRouterState state) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 300),
    reverseTransitionDuration: const Duration(milliseconds: 250),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curve = CurvedAnimation(parent: animation, curve: Curves.easeOut);
      return FadeTransition(
        opacity: curve,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.04),
            end: Offset.zero,
          ).animate(curve),
          child: child,
        ),
      );
    },
  );
}

/// Navigation guard rules. Auth is a one-way checkpoint: authenticated
/// users are never sent to an auth route, and the questionnaire, loading,
/// and panel (intro) steps are unreachable without authentication.
String? resolveRedirect({
  required String location,
  required bool onboardingCompleted,
  required bool isAuthenticated,
}) {
  final isOnboarding = location.startsWith(AppRoutes.onboarding);
  final isAuthRoute =
      location == AppRoutes.signup || location == AppRoutes.login;
  final requiresAuth =
      location == AppRoutes.onboardingSteps ||
      location == AppRoutes.onboardingLoading ||
      // The intro hosts the data-input panel, whose scans and dictation call
      // the AI routes that now require a Firebase ID token (Phase F).
      location == AppRoutes.onboardingIntro;

  // Finished onboarding never renders an onboarding route — deep links
  // included. Checked first so the requiresAuth gate below cannot bounce a
  // completed user through /onboarding on the way home.
  if (onboardingCompleted && isOnboarding) {
    return AppRoutes.home;
  }

  if (isAuthenticated && isAuthRoute) {
    return onboardingCompleted ? AppRoutes.home : AppRoutes.onboardingLoading;
  }

  // Returning user (signed in, still onboarding) skips GetStarted and
  // resumes the questionnaire.
  if (isAuthenticated &&
      !onboardingCompleted &&
      location == AppRoutes.onboarding) {
    return AppRoutes.onboardingSteps;
  }

  if (!isAuthenticated && requiresAuth) {
    return AppRoutes.onboarding;
  }

  if (!onboardingCompleted && !isOnboarding && !isAuthRoute) {
    return AppRoutes.onboarding;
  }

  return null;
}

class _RouterRefreshNotifier extends ChangeNotifier {
  void refresh() => notifyListeners();
}

/// Tracks an in-flight `?return=1` auth flow entered while unauthenticated so
/// `AuthWallBottomSheet`'s caller can `context.pop(true)` on sign-in, while
/// blocking already-authenticated users from landing on `/login?return=1` or
/// `/signup?return=1`.
@visibleForTesting
class ReturnAuthGuard {
  bool _allowReturnAuthPop = false;

  String? redirect({
    required Uri uri,
    required bool onboardingCompleted,
    required bool isAuthenticated,
  }) {
    final isReturnAuth =
        onboardingCompleted &&
        uri.queryParameters['return'] == '1' &&
        (uri.path == AppRoutes.login || uri.path == AppRoutes.signup);

    if (isReturnAuth) {
      if (!isAuthenticated) {
        _allowReturnAuthPop = true;
        return null;
      }
      if (_allowReturnAuthPop) {
        return null;
      }
    } else {
      _allowReturnAuthPop = false;
    }

    return resolveRedirect(
      location: uri.path,
      onboardingCompleted: onboardingCompleted,
      isAuthenticated: isAuthenticated,
    );
  }

  void onRoutePathChanged(String path) {
    if (path != AppRoutes.login && path != AppRoutes.signup) {
      _allowReturnAuthPop = false;
    }
  }
}

final routerProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _RouterRefreshNotifier();
  ref.listen<bool>(onboardingProvider, (_, _) => refreshNotifier.refresh());
  ref.listen(authStateProvider, (_, _) => refreshNotifier.refresh());

  final returnAuthGuard = ReturnAuthGuard();

  late final GoRouter router;
  router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: AppRoutes.home,
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final onboardingCompleted = ref.read(onboardingProvider);

      fb.User? fbUser;
      try {
        fbUser = fb.FirebaseAuth.instance.currentUser;
      } catch (_) {}
      final isUnverifiedPassword =
          fbUser != null &&
          fbUser.providerData.any((p) => p.providerId == 'password') &&
          !fbUser.emailVerified;
      final isAuthenticated =
          (ref.read(authStateProvider).value != null || fbUser != null) &&
          !isUnverifiedPassword;

      return returnAuthGuard.redirect(
        uri: state.uri,
        onboardingCompleted: onboardingCompleted,
        isAuthenticated: isAuthenticated,
      );
    },
    observers: [PosthogObserver()],
    routes: [
      // Auth Routes
      GoRoute(
        path: AppRoutes.login,
        pageBuilder: (context, state) =>
            _buildPage(const CleverLoginPage(), state),
      ),
      GoRoute(
        path: AppRoutes.signup,
        pageBuilder: (context, state) =>
            _buildPage(const CleverSignupPage(), state),
      ),

      GoRoute(
        path: AppRoutes.error,
        pageBuilder: (context, state) {
          final args = state.extra as ErrorPageArgs?;
          return _buildPage(
            ErrorPage(
              args:
                  args ??
                  ErrorPageArgs(
                    title: AppLocalizations.of(context)!.unknownError,
                    message: AppLocalizations.of(context)!.unknownErrorDesc,
                  ),
            ),
            state,
          );
        },
      ),

      // Onboarding Flow
      GoRoute(
        path: AppRoutes.onboarding,
        pageBuilder: (context, state) =>
            _buildPage(const CleverGetStartedPage(), state),
        routes: [
          GoRoute(
            path: 'legal',
            pageBuilder: (context, state) => _buildPage(
              CleverLegalPage(
                doc: state.extra is CleverLegalDoc
                    ? state.extra! as CleverLegalDoc
                    : CleverLegalDoc.privacy,
              ),
              state,
            ),
          ),
          GoRoute(
            path: 'steps',
            pageBuilder: (context, state) => _buildPage(
              CleverWelcomeQuestionnairePage(
                onCompleted: () => context.go(AppRoutes.onboardingIntro),
              ),
              state,
            ),
          ),
          GoRoute(
            path: 'intro',
            pageBuilder: (context, state) =>
                _buildPage(const CleverCareerBankIntroPage(), state),
          ),
          GoRoute(
            path: 'loading',
            pageBuilder: (context, state) =>
                _buildPage(const CleverAuthLoadingPage(), state),
          ),
        ],
      ),

      StatefulShellRoute(
        builder: (context, state, navigationShell) {
          return MainWrapperPage(navigationShell: navigationShell);
        },
        navigatorContainerBuilder: (context, navigationShell, children) {
          return AnimatedBranchContainer(
            currentIndex: navigationShell.currentIndex,
            children: children,
          );
        },
        branches: [
          // Branch 0: Home
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) => const HomePage(),
              ),
            ],
          ),
          // Branch 1: Drafts (My CVs)
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.drafts,
                builder: (context, state) => const DraftsPage(),
              ),
            ],
          ),
          // Branch 2: Profile
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                builder: (context, state) => const ProfilePage(),
                routes: [
                  GoRoute(
                    path: 'help',
                    parentNavigatorKey: _rootNavigatorKey,
                    pageBuilder: (context, state) =>
                        _buildPage(const HelpPage(), state),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),

      GoRoute(
        path: AppRoutes.transactionHistory,
        pageBuilder: (context, state) =>
            _buildPage(const TransactionHistoryPage(), state),
      ),

      GoRoute(
        path: AppRoutes.notifications,
        pageBuilder: (context, state) =>
            _buildPage(const NotificationPage(), state),
      ),

      GoRoute(
        path: AppRoutes.feedback,
        pageBuilder: (context, state) =>
            _buildPage(const FeedbackPage(), state),
      ),
      GoRoute(
        path: AppRoutes.legal,
        pageBuilder: (context, state) => _buildPage(
          CleverLegalPage(
            doc: state.extra is CleverLegalDoc
                ? state.extra! as CleverLegalDoc
                : CleverLegalDoc.privacy,
          ),
          state,
        ),
      ),
      GoRoute(
        path: AppRoutes.createJobInput,
        pageBuilder: (context, state) {
          final jobInput = state.extra as JobInput?;
          return _buildPage(JobInputPage(initialJobInput: jobInput), state);
        },
      ),
      GoRoute(
        path: AppRoutes.createUserData,
        pageBuilder: (context, state) {
          final tailoredResult = state.extra as TailoredCVResult?;
          return _buildPage(
            UserDataFormPage(tailoredResult: tailoredResult),
            state,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.createStyleSelection,
        pageBuilder: (context, state) =>
            _buildPage(const StyleSelectionPage(), state),
      ),
      GoRoute(
        path: AppRoutes.createTemplatePreview,
        pageBuilder: (context, state) =>
            _buildPage(const TemplatePreviewPage(), state),
      ),
    ],
  );
  void syncReturnFlagOnRouteChange() {
    returnAuthGuard.onRoutePathChanged(
      router.routerDelegate.currentConfiguration.uri.path,
    );
  }

  router.routerDelegate.addListener(syncReturnFlagOnRouteChange);

  ref.onDispose(() {
    router.routerDelegate.removeListener(syncReturnFlagOnRouteChange);
    router.dispose();
    refreshNotifier.dispose();
  });
  return router;
});

class AnimatedBranchContainer extends StatefulWidget {
  final int currentIndex;
  final List<Widget> children;

  const AnimatedBranchContainer({
    super.key,
    required this.currentIndex,
    required this.children,
  });

  @override
  State<AnimatedBranchContainer> createState() =>
      _AnimatedBranchContainerState();
}

class _AnimatedBranchContainerState extends State<AnimatedBranchContainer> {
  int _previousIndex = 0;

  @override
  void didUpdateWidget(covariant AnimatedBranchContainer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentIndex != widget.currentIndex) {
      _previousIndex = oldWidget.currentIndex;
    }
  }

  @override
  Widget build(BuildContext context) {
    final goingForward = widget.currentIndex >= _previousIndex;

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 250),
      switchInCurve: Curves.easeInOut,
      switchOutCurve: Curves.easeInOut,
      transitionBuilder: (child, animation) {
        final isIncoming = child.key == ValueKey(widget.currentIndex);
        final beginOffset = isIncoming
            ? Offset(goingForward ? 0.25 : -0.25, 0)
            : Offset(goingForward ? -0.25 : 0.25, 0);

        return SlideTransition(
          position: Tween<Offset>(
            begin: beginOffset,
            end: Offset.zero,
          ).animate(animation),
          child: FadeTransition(opacity: animation, child: child),
        );
      },
      child: KeyedSubtree(
        key: ValueKey(widget.currentIndex),
        child: widget.children[widget.currentIndex],
      ),
    );
  }
}
