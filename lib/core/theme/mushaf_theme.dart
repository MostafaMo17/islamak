import 'dart:ui' show Color;

import 'package:sakina/core/constants/app_enums.dart';
import 'package:sakina/core/theme/app_colors.dart';

/// Colours of the Mushaf page. Chosen by the reader independently of the app's
/// light/dark mode, which is why this is not a `ThemeExtension`.
final class MushafThemeColors {
  const MushafThemeColors._({
    required this.background,
    required this.text,
    required this.marker,
  });

  factory MushafThemeColors.of(MushafReadingTheme theme) => switch (theme) {
    MushafReadingTheme.paper => paper,
    MushafReadingTheme.sepia => sepia,
    MushafReadingTheme.night => night,
  };

  final Color background;
  final Color text;

  /// Ayah-end markers and page ornaments.
  final Color marker;

  static const MushafThemeColors paper = MushafThemeColors._(
    background: AppColors.mushafPaper,
    text: AppColors.lightText,
    marker: AppColors.lightAccent,
  );

  static const MushafThemeColors sepia = MushafThemeColors._(
    background: AppColors.mushafSepia,
    text: Color(0xFF3A2E1F),
    marker: Color(0xFF96733A),
  );

  static const MushafThemeColors night = MushafThemeColors._(
    background: AppColors.mushafNight,
    text: Color(0xFFE2DED4),
    marker: AppColors.darkAccent,
  );
}
