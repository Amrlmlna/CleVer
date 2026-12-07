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
  if (CleverMotion.reduceMotion(context)) {
    final fade = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOut,
      reverseCurve: Curves.easeIn,
    );
    return FadeTransition(opacity: fade, child: child);
  }

  switch (kind) {
    case CleverTransitionKind.push:
      final primary = CurvedAnimation(
        parent: animation,
        curve: CleverMotion.easeOut,
        reverseCurve: CleverMotion.exitCurve,
      );
      final secondary = CurvedAnimation(
        parent: secondaryAnimation,
        curve: CleverMotion.easeOut,
        reverseCurve: CleverMotion.exitCurve,
      );
      return SlideTransition(
        position: Tween<Offset>(
          begin: Offset.zero,
          end: const Offset(-0.025, 0),
        ).animate(secondary),
        child: FadeTransition(
          opacity: primary,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.06, 0),
              end: Offset.zero,
            ).animate(primary),
            child: child,
          ),
        ),
      );
    case CleverTransitionKind.modal:
      final primary = CurvedAnimation(
        parent: animation,
        curve: CleverMotion.drawer,
        reverseCurve: CleverMotion.exitCurve,
      );
      return FadeTransition(
        opacity: primary,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.05),
            end: Offset.zero,
          ).animate(primary),
          child: child,
        ),
      );
    case CleverTransitionKind.fade:
      final primary = CurvedAnimation(
        parent: animation,
        curve: CleverMotion.easeOut,
        reverseCurve: CleverMotion.exitCurve,
      );
      return FadeTransition(opacity: primary, child: child);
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
