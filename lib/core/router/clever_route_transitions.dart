import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme/clever/clever_motion.dart';

enum CleverTransitionKind { push, modal, fade }

CustomTransitionPage<void> buildCleverPage({
  required Widget child,
  required GoRouterState state,
  CleverTransitionKind kind = CleverTransitionKind.push,
}) {
  final (enterDuration, exitDuration) = switch (kind) {
    CleverTransitionKind.push => (
        CleverMotion.transition,
        CleverMotion.reverseTransition,
      ),
    CleverTransitionKind.modal => (
        CleverMotion.sheet,
        const Duration(milliseconds: 220),
      ),
    CleverTransitionKind.fade => (
        const Duration(milliseconds: 220),
        CleverMotion.fast,
      ),
  };

  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: enterDuration,
    reverseTransitionDuration: exitDuration,
    transitionsBuilder: (context, animation, secondaryAnimation, child) =>
        _buildTransition(
          context: context,
          animation: animation,
          secondaryAnimation: secondaryAnimation,
          child: child,
          kind: kind,
        ),
  );
}

Widget _buildTransition({
  required BuildContext context,
  required Animation<double> animation,
  required Animation<double> secondaryAnimation,
  required Widget child,
  required CleverTransitionKind kind,
}) {
  final isReverse = animation.status == AnimationStatus.reverse;

  if (CleverMotion.reduceMotion(context)) {
    final curve = isReverse ? Curves.easeIn : Curves.easeOut;
    return FadeTransition(
      opacity: animation.drive(CurveTween(curve: curve)),
      child: child,
    );
  }

  switch (kind) {
    case CleverTransitionKind.push:
      final curve = isReverse ? CleverMotion.exitCurve : CleverMotion.easeOut;
      final secondaryCurve = secondaryAnimation.status == AnimationStatus.reverse
          ? CleverMotion.exitCurve
          : CleverMotion.easeOut;
      final primaryOpacity = animation.drive(CurveTween(curve: curve));
      final primarySlide = animation.drive(
        Tween<Offset>(
          begin: const Offset(0.06, 0),
          end: Offset.zero,
        ).chain(CurveTween(curve: curve)),
      );
      final secondarySlide = secondaryAnimation.drive(
        Tween<Offset>(
          begin: Offset.zero,
          end: const Offset(-0.025, 0),
        ).chain(CurveTween(curve: secondaryCurve)),
      );
      return SlideTransition(
        position: secondarySlide,
        child: FadeTransition(
          opacity: primaryOpacity,
          child: SlideTransition(
            position: primarySlide,
            child: child,
          ),
        ),
      );
    case CleverTransitionKind.modal:
      final curve = isReverse ? CleverMotion.exitCurve : CleverMotion.drawer;
      return FadeTransition(
        opacity: animation.drive(CurveTween(curve: curve)),
        child: SlideTransition(
          position: animation.drive(
            Tween<Offset>(
              begin: const Offset(0, 0.05),
              end: Offset.zero,
            ).chain(CurveTween(curve: curve)),
          ),
          child: child,
        ),
      );
    case CleverTransitionKind.fade:
      final curve = isReverse ? CleverMotion.exitCurve : CleverMotion.easeOut;
      return FadeTransition(
        opacity: animation.drive(CurveTween(curve: curve)),
        child: child,
      );
  }
}

/// Shared-axis push builder for imperative [MaterialPageRoute] navigation so
/// routes outside GoRouter (e.g. Paywall -> Legal) match the rest of the app.
class CleverPageTransitionsBuilder extends PageTransitionsBuilder {
  const CleverPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return _buildTransition(
      context: context,
      animation: animation,
      secondaryAnimation: secondaryAnimation,
      child: child,
      kind: route.fullscreenDialog
          ? CleverTransitionKind.modal
          : CleverTransitionKind.push,
    );
  }
}
