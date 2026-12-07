import 'package:flutter/material.dart';

/// Motion tokens for Clever 2.0 transitions and micro-interactions.
abstract final class CleverMotion {
  static const Duration micro = Duration(milliseconds: 140);
  static const Duration fast = Duration(milliseconds: 180);
  static const Duration transition = Duration(milliseconds: 260);
  static const Duration reverseTransition = Duration(milliseconds: 200);
  static const Duration sheet = Duration(milliseconds: 280);
  static const Duration reduced = Duration(milliseconds: 120);

  static const Curve easeOut = Cubic(0.23, 1.0, 0.32, 1.0);
  static const Curve easeInOut = Cubic(0.77, 0.0, 0.175, 1.0);
  static const Curve drawer = Cubic(0.32, 0.72, 0.0, 1.0);
  static const Curve exitCurve = Cubic(0.4, 0.0, 1.0, 1.0);

  // Legacy alias used across existing widgets.
  static const Curve transitionCurve = easeOut;

  static bool reduceMotion(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;
}
