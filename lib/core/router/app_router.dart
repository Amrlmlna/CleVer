import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart' as fb;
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
import '../../presentation/drafts/providers/application_library_provider.dart';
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
import '../../domain/entities/cover_letter.dart';
import '../../domain/entities/tailored_cv_result.dart';
import '../../domain/entities/job_input.dart';
import '../../presentation/cover_letter/pages/cover_letter_editor_page.dart';
import '../../presentation/cover_letter/pages/cover_letter_preview_page.dart';
import '../../presentation/cover_letter/pages/cover_letter_setup_page.dart';
import 'package:clever/l10n/generated/app_localizations.dart';
import 'app_routes.dart';
import 'clever_route_transitions.dart';
import '../theme/clever/clever_motion.dart';
import '../services/notification_controller.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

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

  // Returning user (signed in, still onboarding) routes through loading to
  // check cloud profile before resuming the questionnaire.
  if (isAuthenticated &&
      !onboardingCompleted &&
      location == AppRoutes.onboarding) {
    return AppRoutes.onboardingLoading;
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
    routes: [
      // Auth Routes
      GoRoute(
        path: AppRoutes.login,
        pageBuilder: (context, state) => buildCleverPage(
          child: const CleverLoginPage(),
          state: state,
          kind: CleverTransitionKind.modal,
        ),
      ),
      GoRoute(
        path: AppRoutes.signup,
        pageBuilder: (context, state) => buildCleverPage(
          child: const CleverSignupPage(),
          state: state,
          kind: CleverTransitionKind.modal,
        ),
      ),

      GoRoute(
        path: AppRoutes.error,
        pageBuilder: (context, state) {
          final args = state.extra as ErrorPageArgs?;
          return buildCleverPage(
            child: ErrorPage(
              args:
                  args ??
                  ErrorPageArgs(
                    title: AppLocalizations.of(context)!.unknownError,
                    message: AppLocalizations.of(context)!.unknownErrorDesc,
                  ),
            ),
            state: state,
            kind: CleverTransitionKind.modal,
          );
        },
      ),

      // Onboarding Flow
      GoRoute(
        path: AppRoutes.onboarding,
        pageBuilder: (context, state) => buildCleverPage(
          child: const CleverGetStartedPage(),
          state: state,
          kind: CleverTransitionKind.fade,
        ),
        routes: [
          GoRoute(
            path: 'legal',
            pageBuilder: (context, state) => buildCleverPage(
              child: CleverLegalPage(
                doc: state.extra is CleverLegalDoc
                    ? state.extra! as CleverLegalDoc
                    : CleverLegalDoc.privacy,
              ),
              state: state,
              kind: CleverTransitionKind.push,
            ),
          ),
          GoRoute(
            path: 'steps',
            pageBuilder: (context, state) => buildCleverPage(
              child: CleverWelcomeQuestionnairePage(
                onCompleted: () => context.go(AppRoutes.onboardingIntro),
              ),
              state: state,
              kind: CleverTransitionKind.fade,
            ),
          ),
          GoRoute(
            path: 'intro',
            pageBuilder: (context, state) => buildCleverPage(
              child: const CleverCareerBankIntroPage(),
              state: state,
              kind: CleverTransitionKind.fade,
            ),
          ),
          GoRoute(
            path: 'loading',
            pageBuilder: (context, state) => buildCleverPage(
              child: const CleverAuthLoadingPage(),
              state: state,
              kind: CleverTransitionKind.fade,
            ),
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
                routes: [
                  GoRoute(
                    path: 'folder',
                    parentNavigatorKey: _rootNavigatorKey,
                    pageBuilder: (context, state) {
                      final fromGrid =
                          state.extra == CleverTransitionKind.folder;
                      return buildCleverPage(
                        child: DraftFolderPage(
                          folderKey: state.uri.queryParameters['folder'],
                          applicationId:
                              state.uri.queryParameters['application'],
                          animateFromGrid: fromGrid,
                        ),
                        state: state,
                        kind: fromGrid
                            ? CleverTransitionKind.folder
                            : CleverTransitionKind.fade,
                        reduceMotion: CleverMotion.reduceMotion(context),
                      );
                    },
                  ),
                  GoRoute(
                    path: 'archive',
                    parentNavigatorKey: _rootNavigatorKey,
                    pageBuilder: (context, state) => buildCleverPage(
                      child: const DraftArchivePage(),
                      state: state,
                      kind: CleverTransitionKind.fade,
                    ),
                  ),
                ],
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
                    pageBuilder: (context, state) => buildCleverPage(
                      child: const HelpPage(),
                      state: state,
                      kind: CleverTransitionKind.push,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),

      GoRoute(
        path: AppRoutes.transactionHistory,
        pageBuilder: (context, state) => buildCleverPage(
          child: const TransactionHistoryPage(),
          state: state,
          kind: CleverTransitionKind.push,
        ),
      ),

      GoRoute(
        path: AppRoutes.notifications,
        pageBuilder: (context, state) => buildCleverPage(
          child: const NotificationPage(),
          state: state,
          kind: CleverTransitionKind.push,
        ),
      ),

      GoRoute(
        path: AppRoutes.feedback,
        pageBuilder: (context, state) => buildCleverPage(
          child: const FeedbackPage(),
          state: state,
          kind: CleverTransitionKind.push,
        ),
      ),
      GoRoute(
        path: AppRoutes.legal,
        pageBuilder: (context, state) => buildCleverPage(
          child: CleverLegalPage(
            doc: state.extra is CleverLegalDoc
                ? state.extra! as CleverLegalDoc
                : CleverLegalDoc.privacy,
          ),
          state: state,
          kind: CleverTransitionKind.push,
        ),
      ),
      GoRoute(
        path: AppRoutes.createJobInput,
        pageBuilder: (context, state) {
          final jobInput = state.extra as JobInput?;
          return buildCleverPage(
            child: JobInputPage(initialJobInput: jobInput),
            state: state,
            kind: CleverTransitionKind.push,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.createUserData,
        pageBuilder: (context, state) {
          final tailoredResult = state.extra as TailoredCVResult?;
          return buildCleverPage(
            child: UserDataFormPage(tailoredResult: tailoredResult),
            state: state,
            kind: CleverTransitionKind.push,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.createStyleSelection,
        pageBuilder: (context, state) => buildCleverPage(
          child: const StyleSelectionPage(),
          state: state,
          kind: CleverTransitionKind.push,
        ),
      ),
      GoRoute(
        path: AppRoutes.createTemplatePreview,
        pageBuilder: (context, state) => buildCleverPage(
          child: const TemplatePreviewPage(),
          state: state,
          kind: CleverTransitionKind.template,
          reduceMotion: CleverMotion.reduceMotion(context),
        ),
      ),
      GoRoute(
        path: AppRoutes.coverLetterSetup,
        pageBuilder: (context, state) {
          final args = state.extra is CoverLetterSetupArgs
              ? state.extra! as CoverLetterSetupArgs
              : null;
          return buildCleverPage(
            child: CoverLetterSetupPage(args: args),
            state: state,
            kind: CleverTransitionKind.push,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.coverLetterEditor,
        pageBuilder: (context, state) {
          final letter = state.extra as CoverLetter;
          return buildCleverPage(
            child: CoverLetterEditorPage(letter: letter),
            state: state,
            kind: CleverTransitionKind.push,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.coverLetterPreview,
        pageBuilder: (context, state) {
          final letter = state.extra as CoverLetter;
          return buildCleverPage(
            child: CoverLetterPreviewPage(letter: letter),
            state: state,
            kind: CleverTransitionKind.push,
          );
        },
      ),
    ],
  );
  void syncReturnFlagOnRouteChange() {
    returnAuthGuard.onRoutePathChanged(
      router.routerDelegate.currentConfiguration.uri.path,
    );
  }

  router.routerDelegate.addListener(syncReturnFlagOnRouteChange);

  void openNotification() {
    final destination = NotificationController.destination.value;
    if (destination == null || !ref.read(onboardingProvider)) return;
    final auth = ref.read(authStateProvider);
    if (auth.isLoading) return;
    NotificationController.destination.value = null;
    if (destination.uid != null && destination.uid != auth.value?.uid) return;
    final id = destination.notificationId;
    if (id != null) {
      unawaited(
        ref
            .read(applicationLibraryProvider.notifier)
            .markRead(id)
            .catchError((Object _) {}),
      );
    }
    router.go(destination.location);
  }

  bool disposed = false;
  void queueNotification() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!disposed) openNotification();
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  NotificationController.destination.addListener(queueNotification);
  ref.listen(authStateProvider, (_, _) => queueNotification());
  ref.listen(onboardingProvider, (_, _) => queueNotification());
  final reminderListener = NotificationController.displayStreamController.stream
      .listen((notification) {
        if (notification.payload?['type'] == 'application_reminder') {
          unawaited(ref.read(applicationLibraryProvider.notifier).refresh());
        }
      });
  queueNotification();

  ref.onDispose(() {
    disposed = true;
    NotificationController.destination.removeListener(queueNotification);
    unawaited(reminderListener.cancel());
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
    final reduceMotion = CleverMotion.reduceMotion(context);

    return AnimatedSwitcher(
      duration: reduceMotion ? CleverMotion.reduced : CleverMotion.fast,
      switchInCurve: CleverMotion.easeOut,
      switchOutCurve: CleverMotion.easeOut,
      transitionBuilder: (child, animation) {
        if (reduceMotion) {
          return FadeTransition(opacity: animation, child: child);
        }
        final isIncoming = child.key == ValueKey(widget.currentIndex);
        final beginOffset = isIncoming
            ? Offset(goingForward ? 0.03 : -0.03, 0)
            : Offset(goingForward ? -0.03 : 0.03, 0);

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
