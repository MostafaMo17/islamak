import 'package:material_ui/material_ui.dart';

/// Font families are names only: until the `.ttf` files are declared in
/// `pubspec.yaml`, Flutter silently uses the fallbacks below.
abstract final class AppTypography {
  static const String uiFamily = 'IBMPlexSansArabic';
  static const String quranFamily = 'UthmanicHafs';

  static const List<String> uiFallback = ['Noto Sans Arabic', 'sans-serif'];
  static const List<String> quranFallback = ['Noto Naskh Arabic', 'serif'];

  static const List<FontFeature> _tabular = [FontFeature.tabularFigures()];

  /// Letter spacing is always zero: any tracking breaks Arabic joining.
  static TextTheme textTheme(Color text, Color muted) {
    TextStyle style(
      double size,
      FontWeight weight,
      double height,
      Color color,
    ) {
      return TextStyle(
        fontFamily: uiFamily,
        fontFamilyFallback: uiFallback,
        fontSize: size,
        fontWeight: weight,
        height: height,
        letterSpacing: 0,
        color: color,
      );
    }

    const regular = FontWeight.w400;
    const medium = FontWeight.w500;
    const semiBold = FontWeight.w600;
    return TextTheme(
      displayLarge: style(48, semiBold, 1.3, text),
      displayMedium: style(40, semiBold, 1.3, text),
      displaySmall: style(34, semiBold, 1.3, text),
      headlineLarge: style(30, semiBold, 1.4, text),
      headlineMedium: style(26, semiBold, 1.4, text),
      headlineSmall: style(22, semiBold, 1.4, text),
      titleLarge: style(20, semiBold, 1.5, text),
      titleMedium: style(17, medium, 1.5, text),
      titleSmall: style(15, medium, 1.5, text),
      bodyLarge: style(17, regular, 1.7, text),
      bodyMedium: style(15, regular, 1.7, text),
      bodySmall: style(13, regular, 1.6, muted),
      labelLarge: style(15, medium, 1.4, text),
      labelMedium: style(13, medium, 1.4, muted),
      labelSmall: style(12, medium, 1.4, muted),
    );
  }

  /// [style] with digits of equal width, for times and small counters.
  static TextStyle tabular(TextStyle style) =>
      style.copyWith(fontFeatures: _tabular);

  /// Prayer countdowns: digits keep a fixed width so the text does not jitter.
  static TextStyle countdown(BuildContext context) =>
      Theme.of(context).textTheme.displaySmall!
          .copyWith(fontFeatures: _tabular);

  /// Tasbih and Adhkar repeat counters.
  static TextStyle counter(BuildContext context) =>
      Theme.of(context).textTheme.displayLarge!
          .copyWith(fontFeatures: _tabular);

  /// Gold headings. Large and bold on purpose: `tertiary` gold is not dark
  /// enough for smaller text on light surfaces.
  static TextStyle goldHeading(BuildContext context) {
    final theme = Theme.of(context);
    return theme.textTheme.titleLarge!.copyWith(
      fontWeight: FontWeight.w700,
      color: theme.colorScheme.tertiary,
    );
  }

  static TextStyle quran({required double fontSize, required Color color}) {
    return TextStyle(
      fontFamily: quranFamily,
      fontFamilyFallback: quranFallback,
      fontSize: fontSize,
      height: 2,
      letterSpacing: 0,
      color: color,
    );
  }
}
