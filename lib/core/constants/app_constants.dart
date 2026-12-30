import 'dart:ui' show Locale;

/// App-wide constants. Rename the app here (and in
/// `android/app/src/main/res/values/strings.xml` for the launcher label).
abstract final class AppConstants {
  static const String appName = 'سَكينة';

  /// Must match the channel registered by the native Kotlin side.
  static const String adhanChannel = 'com.sakina/adhan';

  static const String databaseFileName = 'sakina.sqlite';

  static const Locale defaultLocale = Locale('ar', 'EG');
  static const List<Locale> supportedLocales = [
    Locale('ar', 'EG'),
    Locale('ar'),
  ];

  static const int totalSurahs = 114;
  static const int totalMushafPages = 604;
  static const int totalJuz = 30;

  static const int maxHijriOffsetDays = 2;
  static const String defaultMuadhinId = 'default';
  static const int defaultPreAdhanMinutes = 10;
}
