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
    caption: AppColors.darkAccent,
  ),
  paper(
    'الورقي',
    background: AppColors.mushafPaper,
    text: AppColors.mushafPaperInk,
    muted: AppColors.lightTextMuted,
    gold: AppColors.lightAccent,
    caption: AppColors.lightAccentText,
  ),
  night(
    'الليلي',
    background: AppColors.mushafNight,
    text: AppColors.mushafNightInk,
    muted: AppColors.darkTextMuted,
    gold: AppColors.darkAccent,
    caption: AppColors.darkAccent,
  );

  const ShareCardTheme(
    this.labelAr, {
    required this.background,
    required this.text,
    required this.muted,
    required this.gold,
    required this.caption,
  });

  final String labelAr;
  final Color background;
  final Color text;
  final Color muted;

  /// For the frame and ornaments. Not for text: too faint on paper.
  final Color gold;
  final Color caption;
}
