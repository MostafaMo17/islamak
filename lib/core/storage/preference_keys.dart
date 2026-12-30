import 'package:sakina/core/constants/app_enums.dart';

/// Storage keys. A key missing from [all] cannot be read or written, because
/// [all] is the allow-list of the underlying cache.
abstract final class PreferenceKeys {
  static const String themeMode = 'app.themeMode';
  static const String onboardingCompleted = 'app.onboardingCompleted';
  static const String activeFontScale = 'app.fontScale';
  static const String selectedLanguage = 'app.language';

  static const String mushafLastPage = 'mushaf.lastPage';
  static const String mushafReadingTheme = 'mushaf.readingTheme';
  static const String mushafFontSize = 'mushaf.fontSize';
  static const String tafsirFontSize = 'mushaf.tafsirFontSize';
  static const String autoScrollSpeedIdx = 'mushaf.autoScrollSpeedIdx';
  static const String keepScreenOn = 'mushaf.keepScreenOn';

  static const String cityId = 'prayer.cityId';
  static const String gpsLat = 'prayer.gpsLat';
  static const String gpsLng = 'prayer.gpsLng';
  static const String gpsCountryCode = 'prayer.gpsCountryCode';
  static const String gpsLabel = 'prayer.gpsLabel';
  static const String calcMethod = 'prayer.calcMethod';
  static const String madhab = 'prayer.madhab';
  static const String hijriOffsetDays = 'prayer.hijriOffsetDays';

  static const String muadhinId = 'adhan.muadhinId';
  static const String preAdhanEnabled = 'adhan.preAdhanEnabled';
  static const String preAdhanMinutes = 'adhan.preAdhanMinutes';

  static const String tasbihHaptics = 'tasbih.haptics';
  static const String adhkarAutoAdvance = 'adhkar.autoAdvance';
  static const String readingFontSize = 'zad.fontSize';

  static String prayerAdjustment(PrayerSlot slot) =>
      'prayer.adjust.${slot.key}';
  static String adhanEnabled(PrayerSlot slot) => 'adhan.enabled.${slot.key}';

  static final Set<String> all = {
    themeMode,
    onboardingCompleted,
    activeFontScale,
    selectedLanguage,
    mushafLastPage,
    mushafReadingTheme,
    mushafFontSize,
    tafsirFontSize,
    autoScrollSpeedIdx,
    keepScreenOn,
    cityId,
    gpsLat,
    gpsLng,
    gpsCountryCode,
    gpsLabel,
    calcMethod,
    madhab,
    hijriOffsetDays,
    muadhinId,
    preAdhanEnabled,
    preAdhanMinutes,
    tasbihHaptics,
    adhkarAutoAdvance,
    readingFontSize,
    for (final slot in PrayerSlot.values) ...[
      prayerAdjustment(slot),
      adhanEnabled(slot),
    ],
  };
}
