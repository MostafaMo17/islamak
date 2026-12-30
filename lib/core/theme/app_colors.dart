import 'dart:ui' show Color;

/// Raw palette. Widgets read colours from `Theme.of(context).colorScheme`;
/// only the theme files should reference this class.
abstract final class AppColors {
  // Paper Light
  static const Color lightBackground = Color(0xFFF9F7F2);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightBorder = Color(0xFFEAE5DA);
  static const Color lightPrimary = Color(0xFF1B4332);
  static const Color lightAccent = Color(0xFFB89352);
  static const Color lightText = Color(0xFF1E2421);
  static const Color lightTextMuted = Color(0xFF656C67);
  static const Color lightPrimaryContainer = Color(0xFFE3EDE6);
  static const Color lightError = Color(0xFF9B2C2C);

  // Calm Night
  static const Color darkBackground = Color(0xFF0F1412);
  static const Color darkSurface = Color(0xFF171F1B);
  static const Color darkBorder = Color(0xFF25302B);
  static const Color darkPrimary = Color(0xFF6BA889);
  static const Color darkAccent = Color(0xFFD4B475);
  static const Color darkText = Color(0xFFECEAE4);
  static const Color darkTextMuted = Color(0xFF9DA69F);
  static const Color darkPrimaryContainer = Color(0xFF1F3A2E);
  static const Color darkError = Color(0xFFE59A94);

  // Mushaf reading surfaces
  static const Color mushafPaper = Color(0xFFFBF8F1);
  static const Color mushafSepia = Color(0xFFF4ECD8);
  static const Color mushafNight = Color(0xFF111412);
}
