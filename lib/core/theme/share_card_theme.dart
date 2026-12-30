import 'dart:ui' show Color;

import 'package:sakina/core/theme/app_colors.dart';

/// Colours of a shared image. They belong to the card, not to the app's current
/// light or dark mode.
enum ShareCardTheme {
  lapis(
    'اللازورد',
    background: AppColors.lightPrimary,
    text: AppColors.darkText,
    muted: AppColors.darkTextMuted,
    gold: AppColors.darkAccent,
  ),
  paper(
    'الورقي',
    background: AppColors.mushafPaper,
    text: AppColors.mushafPaperInk,
    muted: AppColors.lightTextMuted,
    gold: AppColors.lightAccent,
  ),
  night(
    'الليلي',
    background: AppColors.mushafNight,
    text: AppColors.mushafNightInk,
    muted: AppColors.darkTextMuted,
    gold: AppColors.darkAccent,
  );

  const ShareCardTheme(
    this.labelAr, {
    required this.background,
    required this.text,
    required this.muted,
    required this.gold,
  });

  final String labelAr;
  final Color background;
  final Color text;
  final Color muted;
  final Color gold;
}
