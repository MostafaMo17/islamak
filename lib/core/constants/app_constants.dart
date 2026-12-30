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
  static const int maxPrayerAdjustmentMinutes = 30;
  static const String defaultMuadhinId = 'default';
  static const int defaultPreAdhanMinutes = 10;

  // --- Dedication (sadaqah jariyah) ---

  static const bool showDedicationOnLaunch = true;
  static const Duration dedicationLaunchDuration = Duration(milliseconds: 2800);

  static const String dedicationLabel = 'صدقة جارية';
  static const String dedicationSubtitle = 'على روح المرحوم';
  static const String dedicationName = 'عبدالله محمد عبدالله ابو العجوز غلاب';
  static const String dedicationPrayerLine =
      'اللهم اغفر له وارحمه، وأسكنه فسيح جناتك، '
      'واجعل هذا العمل في ميزان حسناته';

  /// Optional file: a drawn placeholder is shown while it is missing.
  static const String dedicationPhotoAsset =
      'assets/images/dedication_photo.jpg';

  static const String dedicationHeading =
      '$dedicationLabel $dedicationSubtitle';
  static const String dedicationPersonLine =
      '$dedicationSubtitle $dedicationName';
  static const String dedicationFullLine =
      '$dedicationLabel $dedicationPersonLine';
}
