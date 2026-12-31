import 'dart:ui' show Locale;

/// App-wide constants. To rename the app, change the names here and
/// `android:label` in `AndroidManifest.xml`.
abstract final class AppConstants {
  static const String appName = 'إسلامك';

  /// For file names and other places that need Latin letters.
  static const String appNameLatin = 'Islamak';

  /// As in `pubspec.yaml`, which a test checks.
  static const String appVersion = '1.2.1';
  static const int appBuild = 4;

  /// Where people get the app. Fill it in once it is published: until then the
  /// shared message has no link.
  static const String appDownloadUrl = '';

  /// Must match `MainActivity.kt`.
  static const String nativeChannel = 'com.islamak/adhan';
  static const String compassChannel = 'com.islamak/compass';
  static const String recitationChannel = 'com.islamak/recitation';

  static const String databaseFileName = 'islamak.sqlite';

  static const Locale defaultLocale = Locale('ar', 'EG');
  static const List<Locale> supportedLocales = [
    Locale('ar', 'EG'),
    Locale('ar'),
  ];

  static const int totalSurahs = 114;
  static const int totalAyahs = 6236;
  static const int totalMushafPages = 604;
  static const int totalJuz = 30;

  static const int maxHijriOffsetDays = 2;
  static const int maxPrayerAdjustmentMinutes = 30;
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

  /// What "share the app" sends.
  static const String appShareMessage =
      'تطبيق $appName: المصحف كاملًا مع التفسير، والمواقيت والأذان، والقبلة، '
      'والأذكار. مجاني، بلا إعلانات ولا تتبّع.\n\n'
      '$dedicationFullLine.\n'
      'شاركه، ولك أجر كل من ينتفع به إن شاء الله.'
      '${appDownloadUrl == '' ? '' : '\n\n$appDownloadUrl'}';
}
