import 'dart:ui' show Color;

/// Raw palette: Lapis and Antique Gold on Warm Ivory. Widgets read colours from
/// `Theme.of(context).colorScheme`; only the theme files use this class.
abstract final class AppColors {
  // Light: Warm Ivory & Lapis
  static const Color lightBackground = Color(0xFFF8F5EE);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightBorder = Color(0xFFE7E1D4);
  static const Color lightPrimary = Color(0xFF163244);
  static const Color lightOnPrimary = Color(0xFFFFFFFF);
  static const Color lightText = Color(0xFF1D2328);
  static const Color lightTextMuted = Color(0xFF5A646B);

  /// Rings, hairlines and ornaments only: 2.3:1 on ivory, too faint to read.
  static const Color lightAccent = Color(0xFFC4A05A);

  /// Gold for icons and large bold text. 3.9:1 on ivory and 4.3:1 on white:
  /// enough for those under WCAG AA (3:1), not for body text (4.5:1).
  static const Color lightAccentStrong = Color(0xFF9A7432);

  /// Gold for small text on paper: 4.6:1.
  static const Color lightAccentText = Color(0xFF8F6A2B);

  static const Color lightPrimaryContainer = Color(0xFFE3EAEE);
  static const Color lightError = Color(0xFF9B2C2C);

  // Dark: Midnight Sanctuary
  static const Color darkBackground = Color(0xFF0D1318);
  static const Color darkSurface = Color(0xFF151E26);
  static const Color darkBorder = Color(0xFF24313C);
  static const Color darkPrimary = Color(0xFF7FAEC4);
  static const Color darkOnPrimary = Color(0xFF0D1318);
  static const Color darkText = Color(0xFFEFECE4);
  static const Color darkTextMuted = Color(0xFF9AA6B0);

  /// Readable at any size on the dark surfaces, so it has no strong variant.
  static const Color darkAccent = Color(0xFFD8B779);

  static const Color darkPrimaryContainer = Color(0xFF1D2F3B);
  static const Color darkError = Color(0xFFE59A94);

  // Lapis hero cards, from light to dark. The middle is [lightPrimary].
  static const Color heroLapis = Color(0xFF1E4359);
  static const Color heroMidnight = Color(0xFF102533);

  // Mushaf page and ink
  static const Color mushafPaper = Color(0xFFFBF8F1);
  static const Color mushafPaperInk = Color(0xFF1D2328);
  static const Color mushafSepia = Color(0xFFF3E9D2);
  static const Color mushafSepiaInk = Color(0xFF2B241A);
  static const Color mushafNight = Color(0xFF111518);
  static const Color mushafNightInk = Color(0xFFE6E2D8);

  // Bookmark tags, chosen to stand out on every Mushaf page colour
  static const Color bookmarkGold = Color(0xFFC4A05A);
  static const Color bookmarkLapis = Color(0xFF4F86A6);
  static const Color bookmarkGreen = Color(0xFF5E9A74);
  static const Color bookmarkRose = Color(0xFFC07A86);
}
