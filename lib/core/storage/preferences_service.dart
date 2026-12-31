import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:sakina/core/constants/app_constants.dart';
import 'package:sakina/core/constants/app_enums.dart';
import 'package:sakina/core/constants/reminder_kind.dart';
import 'package:sakina/core/storage/data_revision.dart';
import 'package:sakina/core/storage/preference_keys.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The settings loaded before the first frame. Overridden in `main()`.
final loadedPreferencesProvider = Provider<PreferencesService>(
  (ref) => throw StateError('loadedPreferencesProvider must be overridden'),
);

/// What everything reads settings from. Restoring a backup makes it emit again,
/// so every controller built on it reloads.
final preferencesServiceProvider = Provider<PreferencesService>((ref) {
  ref.watch(dataRevisionProvider);
  return PreferencesService._(ref.watch(loadedPreferencesProvider)._store);
});

/// Typed access to lightweight settings. Reads are synchronous (cached);
/// anything larger or relational belongs in the database.
class PreferencesService {
  PreferencesService._(this._store);

  static Future<PreferencesService> create() async {
    final store = await SharedPreferencesWithCache.create(
      cacheOptions: SharedPreferencesWithCacheOptions(
        allowList: PreferenceKeys.all,
      ),
    );
    return PreferencesService._(store);
  }

  final SharedPreferencesWithCache _store;

  // --- Backup ---

  /// Every setting the user has changed.
  Map<String, Object> exportAll() => {
    for (final key in PreferenceKeys.all) key: ?_store.get(key),
  };

  /// Checks exported settings. Keys this version does not know are dropped; a
  /// value of the wrong type throws a [FormatException].
  static Map<String, Object> validate(Map<String, Object?> exported) => {
    for (final MapEntry(:key, :value) in PreferenceKeys.types.entries)
      if (exported[key] case final stored?)
        key: switch ((value, stored)) {
          (PreferenceType.boolean, final bool v) => v,
          (PreferenceType.integer, final int v) => v,
          (PreferenceType.decimal, final num v) => v.toDouble(),
          (PreferenceType.text, final String v) => v,
          _ => throw FormatException('Setting $key has the wrong type'),
        },
  };

  /// Replaces all settings with [settings], which must have passed [validate].
  Future<void> replaceAll(Map<String, Object> settings) async {
    for (final key in PreferenceKeys.all) {
      switch (settings[key]) {
        case null:
          await _store.remove(key);
        case final bool value:
          await _store.setBool(key, value);
        case final int value:
          await _store.setInt(key, value);
        case final double value:
          await _store.setDouble(key, value);
        case final Object value:
          await _store.setString(key, value as String);
      }
    }
  }

  // --- App state ---

  ThemeMode get themeMode {
    final stored = _store.getString(PreferenceKeys.themeMode);
    return ThemeMode.values.asNameMap()[stored] ?? ThemeMode.system;
  }

  Future<void> setThemeMode(ThemeMode value) =>
      _store.setString(PreferenceKeys.themeMode, value.name);

  bool get onboardingCompleted =>
      _store.getBool(PreferenceKeys.onboardingCompleted) ?? false;

  Future<void> setOnboardingCompleted(bool value) =>
      _store.setBool(PreferenceKeys.onboardingCompleted, value);

  bool get showDedication =>
      _store.getBool(PreferenceKeys.showDedication) ??
      AppConstants.showDedicationOnLaunch;

  Future<void> setShowDedication(bool value) =>
      _store.setBool(PreferenceKeys.showDedication, value);

  double get activeFontScale =>
      _store.getDouble(PreferenceKeys.activeFontScale) ?? 1;

  Future<void> setActiveFontScale(double value) => _store.setDouble(
    PreferenceKeys.activeFontScale,
    value.clamp(0.8, 1.6).toDouble(),
  );

  String get selectedLanguage =>
      _store.getString(PreferenceKeys.selectedLanguage) ??
      AppConstants.defaultLocale.languageCode;

  Future<void> setSelectedLanguage(String value) =>
      _store.setString(PreferenceKeys.selectedLanguage, value);

  // --- Mushaf ---

  int get mushafLastPage => _store.getInt(PreferenceKeys.mushafLastPage) ?? 1;

  Future<void> setMushafLastPage(int value) => _store.setInt(
    PreferenceKeys.mushafLastPage,
    value.clamp(1, AppConstants.totalMushafPages),
  );

  MushafReadingTheme get mushafReadingTheme => enumFromKey(
    MushafReadingTheme.values,
    _store.getString(PreferenceKeys.mushafReadingTheme),
    MushafReadingTheme.paper,
  );

  Future<void> setMushafReadingTheme(MushafReadingTheme value) =>
      _store.setString(PreferenceKeys.mushafReadingTheme, value.key);

  MushafReadingMode get mushafReadingMode => enumFromKey(
    MushafReadingMode.values,
    _store.getString(PreferenceKeys.mushafReadingMode),
    MushafReadingMode.page,
  );

  Future<void> setMushafReadingMode(MushafReadingMode value) =>
      _store.setString(PreferenceKeys.mushafReadingMode, value.key);

  double get mushafFontSize =>
      _store.getDouble(PreferenceKeys.mushafFontSize) ?? 26;

  Future<void> setMushafFontSize(double value) =>
      _store.setDouble(PreferenceKeys.mushafFontSize, value);

  String get tafsirSourceId =>
      _store.getString(PreferenceKeys.tafsirSourceId) ?? 'muyassar';

  Future<void> setTafsirSourceId(String id) =>
      _store.setString(PreferenceKeys.tafsirSourceId, id);

  double get tafsirFontSize =>
      _store.getDouble(PreferenceKeys.tafsirFontSize) ?? 17;

  Future<void> setTafsirFontSize(double value) =>
      _store.setDouble(PreferenceKeys.tafsirFontSize, value);

  int get autoScrollSpeedIdx =>
      _store.getInt(PreferenceKeys.autoScrollSpeedIdx) ?? 1;

  Future<void> setAutoScrollSpeedIdx(int value) =>
      _store.setInt(PreferenceKeys.autoScrollSpeedIdx, value);

  bool get keepScreenOn => _store.getBool(PreferenceKeys.keepScreenOn) ?? true;

  Future<void> setKeepScreenOn(bool value) =>
      _store.setBool(PreferenceKeys.keepScreenOn, value);

  /// Whole pages with the lines of the printed Mushaf, instead of flowing text.
  bool get mushafPrintedPages =>
      _store.getBool(PreferenceKeys.mushafPrintedPages) ?? true;

  Future<void> setMushafPrintedPages(bool value) =>
      _store.setBool(PreferenceKeys.mushafPrintedPages, value);

  // --- Prayer ---

  int? get cityId => _store.getInt(PreferenceKeys.cityId);

  Future<void> setCityId(int? value) =>
      _setOrRemove(PreferenceKeys.cityId, value, _store.setInt);

  double? get gpsLat => _store.getDouble(PreferenceKeys.gpsLat);

  Future<void> setGpsLat(double? value) =>
      _setOrRemove(PreferenceKeys.gpsLat, value, _store.setDouble);

  double? get gpsLng => _store.getDouble(PreferenceKeys.gpsLng);

  Future<void> setGpsLng(double? value) =>
      _setOrRemove(PreferenceKeys.gpsLng, value, _store.setDouble);

  String? get gpsCountryCode => _store.getString(PreferenceKeys.gpsCountryCode);

  Future<void> setGpsCountryCode(String? value) =>
      _setOrRemove(PreferenceKeys.gpsCountryCode, value, _store.setString);

  String? get gpsLabel => _store.getString(PreferenceKeys.gpsLabel);

  Future<void> setGpsLabel(String? value) =>
      _setOrRemove(PreferenceKeys.gpsLabel, value, _store.setString);

  CalcMethod get calcMethod => enumFromKey(
    CalcMethod.values,
    _store.getString(PreferenceKeys.calcMethod),
    CalcMethod.egyptian,
  );

  Future<void> setCalcMethod(CalcMethod value) =>
      _store.setString(PreferenceKeys.calcMethod, value.key);

  AsrMadhab get madhab => enumFromKey(
    AsrMadhab.values,
    _store.getString(PreferenceKeys.madhab),
    AsrMadhab.standard,
  );

  Future<void> setMadhab(AsrMadhab value) =>
      _store.setString(PreferenceKeys.madhab, value.key);

  int get hijriOffsetDays => _store.getInt(PreferenceKeys.hijriOffsetDays) ?? 0;

  Future<void> setHijriOffsetDays(int value) => _store.setInt(
    PreferenceKeys.hijriOffsetDays,
    value.clamp(
      -AppConstants.maxHijriOffsetDays,
      AppConstants.maxHijriOffsetDays,
    ),
  );

  /// Manual correction in minutes, added to the calculated time.
  int prayerAdjustment(PrayerSlot slot) =>
      _store.getInt(PreferenceKeys.prayerAdjustment(slot)) ?? 0;

  Future<void> setPrayerAdjustment(PrayerSlot slot, int minutes) =>
      _store.setInt(
        PreferenceKeys.prayerAdjustment(slot),
        minutes.clamp(
          -AppConstants.maxPrayerAdjustmentMinutes,
          AppConstants.maxPrayerAdjustmentMinutes,
        ),
      );

  // --- Adhan ---

  /// Whether somebody, or the first start, has chosen a voice.
  bool get hasMuadhin => _store.getString(PreferenceKeys.muadhinId) != null;

  Muadhin get muadhin => enumFromKey(
    Muadhin.values,
    _store.getString(PreferenceKeys.muadhinId),
    Muadhin.aaqib,
  );

  Future<void> setMuadhin(Muadhin value) =>
      _store.setString(PreferenceKeys.muadhinId, value.key);

  bool adhanEnabled(PrayerSlot slot) =>
      _store.getBool(PreferenceKeys.adhanEnabled(slot)) ?? slot.isPrayer;

  Future<void> setAdhanEnabled(PrayerSlot slot, bool value) =>
      _store.setBool(PreferenceKeys.adhanEnabled(slot), value);

  bool get preAdhanEnabled =>
      _store.getBool(PreferenceKeys.preAdhanEnabled) ?? false;

  Future<void> setPreAdhanEnabled(bool value) =>
      _store.setBool(PreferenceKeys.preAdhanEnabled, value);

  int get preAdhanMinutes =>
      _store.getInt(PreferenceKeys.preAdhanMinutes) ??
      AppConstants.defaultPreAdhanMinutes;

  Future<void> setPreAdhanMinutes(int value) =>
      _store.setInt(PreferenceKeys.preAdhanMinutes, value);

  /// Off by default: an adhan is an alarm, and rings like one.
  bool get respectSilentMode =>
      _store.getBool(PreferenceKeys.respectSilentMode) ?? false;

  Future<void> setRespectSilentMode(bool value) =>
      _store.setBool(PreferenceKeys.respectSilentMode, value);

  bool reminderEnabled(ReminderKind kind) =>
      _store.getBool(PreferenceKeys.reminderEnabled(kind)) ?? false;

  Future<void> setReminderEnabled(ReminderKind kind, bool value) =>
      _store.setBool(PreferenceKeys.reminderEnabled(kind), value);

  /// Since midnight.
  int reminderMinutes(ReminderKind kind) =>
      (_store.getInt(PreferenceKeys.reminderMinutes(kind)) ??
              kind.defaultMinutes)
          .clamp(0, 24 * 60 - 1);

  Future<void> setReminderMinutes(ReminderKind kind, int value) =>
      _store.setInt(PreferenceKeys.reminderMinutes(kind), value);

  /// `null` until the user chooses one.
  String? get reciterId => _store.getString(PreferenceKeys.reciterId);

  Future<void> setReciterId(String id) =>
      _store.setString(PreferenceKeys.reciterId, id);

  /// Links to recordings that the user added, by voice id.
  Map<String, String> get adhanVoiceLinks {
    try {
      final json = jsonDecode(
        _store.getString(PreferenceKeys.adhanVoiceLinks) ?? '{}',
      );
      return (json as Map<String, Object?>).cast<String, String>();
    } on Object {
      // Nothing worth failing a launch for.
      return const {};
    }
  }

  Future<void> setAdhanVoiceLink(String voiceId, String? link) =>
      _store.setString(
        PreferenceKeys.adhanVoiceLinks,
        jsonEncode({
          for (final MapEntry(:key, :value) in adhanVoiceLinks.entries)
            if (key != voiceId) key: value,
          voiceId: ?link,
        }),
      );

  // --- Zad ---

  bool get tasbihHaptics =>
      _store.getBool(PreferenceKeys.tasbihHaptics) ?? true;

  Future<void> setTasbihHaptics(bool value) =>
      _store.setBool(PreferenceKeys.tasbihHaptics, value);

  /// Whether finishing one dhikr scrolls to the next.
  bool get adhkarAutoAdvance =>
      _store.getBool(PreferenceKeys.adhkarAutoAdvance) ?? true;

  Future<void> setAdhkarAutoAdvance(bool value) =>
      _store.setBool(PreferenceKeys.adhkarAutoAdvance, value);

  /// Text size of adhkar, duas and fiqh.
  double get readingFontSize =>
      _store.getDouble(PreferenceKeys.readingFontSize) ?? 20;

  Future<void> setReadingFontSize(double value) =>
      _store.setDouble(PreferenceKeys.readingFontSize, value);

  Future<void> _setOrRemove<T extends Object>(
    String key,
    T? value,
    Future<void> Function(String key, T value) write,
  ) => value == null ? _store.remove(key) : write(key, value);
}
