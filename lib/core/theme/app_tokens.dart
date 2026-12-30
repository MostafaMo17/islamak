import 'package:flutter/animation.dart';

abstract final class AppMotion {
  static const Duration standard = Duration(milliseconds: 250);
  static const Curve curve = Curves.easeOutCubic;
}

abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
}

abstract final class AppRadius {
  static const double field = 14;
  static const double card = 20;
  static const double sheet = 28;
}
