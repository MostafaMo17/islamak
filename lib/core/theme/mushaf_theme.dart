import 'dart:ui' show Color;

import 'package:sakina/core/constants/app_enums.dart';
import 'package:sakina/core/theme/app_colors.dart';

/// Colours of the Mushaf page. Chosen by the reader independently of the app's
/// light/dark mode, which is why this is not a `ThemeExtension`.
final class MushafThemeColors {
  const MushafThemeColors._({
    required this.background,
    required this.ink,
    required this.marker,
  });

  factory MushafThemeColors.of(MushafReadingTheme theme) => switch (theme) {
    MushafReadingTheme.paper => paper,
    MushafReadingTheme.sepia => sepia,
    MushafReadingTheme.night => night,
  };

  final Color background;
  final Color ink;

  /// Ayah-end markers and page ornaments.
  final Color marker;

  /// Behind the selected ayah.
  Color get highlight => marker.withValues(alpha: 0.22);

  static const MushafThemeColors paper = MushafThemeColors._(
    background: AppColors.mushafPaper,
    ink: AppColors.mushafPaperInk,
    marker: AppColors.lightAccent,
  );

  static const MushafThemeColors sepia = MushafThemeColors._(
    background: AppColors.mushafSepia,
    ink: AppColors.mushafSepiaInk,
    marker: AppColors.lightAccentStrong,
  );

  static const MushafThemeColors night = MushafThemeColors._(
    background: AppColors.mushafNight,
    ink: AppColors.mushafNightInk,
    marker: AppColors.darkAccent,
  );
}
