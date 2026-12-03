import 'package:flutter/material.dart';

class AppMotionScheme {
  const AppMotionScheme._();

  static const Duration fast = Duration(milliseconds: 150);
  static const Duration medium = Duration(milliseconds: 260);
  static const Duration emphasized = Duration(milliseconds: 380);

  static const SpringDescription spatialFast = SpringDescription(
    mass: 1.0,
    stiffness: 520.0,
    damping: 32.0,
  );

  static const SpringDescription spatialDefault = SpringDescription(
    mass: 1.0,
    stiffness: 360.0,
    damping: 26.0,
  );

  static const SpringDescription expressive = SpringDescription(
    mass: 1.0,
    stiffness: 280.0,
    damping: 18.0,
  );

  static bool reduceMotion(BuildContext context) {
    return MediaQuery.maybeDisableAnimationsOf(context) ?? false;
  }

  static Duration durationOrZero(BuildContext context, Duration normal) {
    return reduceMotion(context) ? Duration.zero : normal;
  }
}
