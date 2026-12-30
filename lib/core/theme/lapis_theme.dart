import 'dart:ui' show Color;

import 'package:sakina/core/theme/app_colors.dart';

/// Colours of the lapis hero cards. Text on them comes from the dark theme.
abstract final class LapisTheme {
  static const List<Color> gradient = [
    AppColors.heroLapis,
    AppColors.lightPrimary,
    AppColors.heroMidnight,
  ];

  static const Color border = Color(0x66C4A05A);
  static const Color lattice = AppColors.darkAccent;
}
