import 'package:sakina/core/constants/app_enums.dart';
import 'package:sakina/core/constants/reminder_kind.dart';

enum PreferenceType { boolean, integer, decimal, text }

/// Storage keys. A key missing from [types] cannot be read or written, because
/// they are the allow-list of the underlying cache.
abstract final class PreferenceKeys {
  static const String themeMode = 'app.themeMode';
  static const String onboardingCompleted = 'app.onboardingCompleted';
  static const String showDedication = 'app.showDedication';
  static const String activeFontScale = 'app.fontScale';
  static const String selectedLanguage = 'app.language';

  static const String mushafLastPage = 'mushaf.lastPage';
  static const String mushafReadingTheme = 'mushaf.readingTheme';
  static const String mushafReadingMode = 'mushaf.readingMode';
  static const String mushafFontSize = 'mushaf.fontSize';
  static const String tafsirFontSize = 'mushaf.tafsirFontSize';
  static const String tafsirSourceId = 'mushaf.tafsirSourceId';
  static const String autoScrollSpeedIdx = 'mushaf.autoScrollSpeedIdx';
  static const String keepScreenOn = 'mushaf.keepScreenOn';
  static const String mushafPrintedPages = 'mushaf.printedPages';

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
  static const String reciterId = 'audio.reciterId';

  static const String respectSilentMode = 'adhan.respectSilentMode';

  /// JSON object: voice id to a link the user added.
  static const String adhanVoiceLinks = 'adhan.voiceLinks';

  static const String tasbihHaptics = 'tasbih.haptics';
  static const String adhkarAutoAdvance = 'adhkar.autoAdvance';
  static const String readingFontSize = 'zad.fontSize';

  static String prayerAdjustment(PrayerSlot slot) =>
      'prayer.adjust.${slot.key}';
  static String adhanEnabled(PrayerSlot slot) => 'adhan.enabled.${slot.key}';

  static String reminderEnabled(ReminderKind kind) =>
      'reminders.${kind.key}.enabled';

  static String reminderMinutes(ReminderKind kind) =>
      'reminders.${kind.key}.minutes';

  /// The type of every key, which a restored backup has to match.
  static final Map<String, PreferenceType> types = {
    themeMode: PreferenceType.text,
    onboardingCompleted: PreferenceType.boolean,
    showDedication: PreferenceType.boolean,
    activeFontScale: PreferenceType.decimal,
    selectedLanguage: PreferenceType.text,
    mushafLastPage: PreferenceType.integer,
    mushafReadingTheme: PreferenceType.text,
    mushafReadingMode: PreferenceType.text,
    mushafFontSize: PreferenceType.decimal,
    tafsirFontSize: PreferenceType.decimal,
    tafsirSourceId: PreferenceType.text,
    autoScrollSpeedIdx: PreferenceType.integer,
    keepScreenOn: PreferenceType.boolean,
    mushafPrintedPages: PreferenceType.boolean,
    cityId: PreferenceType.integer,
    gpsLat: PreferenceType.decimal,
    gpsLng: PreferenceType.decimal,
    gpsCountryCode: PreferenceType.text,
    gpsLabel: PreferenceType.text,
    calcMethod: PreferenceType.text,
    madhab: PreferenceType.text,
    hijriOffsetDays: PreferenceType.integer,
    muadhinId: PreferenceType.text,
    preAdhanEnabled: PreferenceType.boolean,
    preAdhanMinutes: PreferenceType.integer,
    reciterId: PreferenceType.text,
    respectSilentMode: PreferenceType.boolean,
    adhanVoiceLinks: PreferenceType.text,
    tasbihHaptics: PreferenceType.boolean,
    adhkarAutoAdvance: PreferenceType.boolean,
    readingFontSize: PreferenceType.decimal,
    for (final kind in ReminderKind.values) ...{
      reminderEnabled(kind): PreferenceType.boolean,
      reminderMinutes(kind): PreferenceType.integer,
    },
    for (final slot in PrayerSlot.values) ...{
      prayerAdjustment(slot): PreferenceType.integer,
      adhanEnabled(slot): PreferenceType.boolean,
    },
  };

  static final Set<String> all = types.keys.toSet();
}
