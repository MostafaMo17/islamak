import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:sakina/core/constants/app_constants.dart';
import 'package:sakina/core/constants/app_enums.dart';
import 'package:sakina/core/storage/preference_keys.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Overridden in `main()` once the store has been loaded.
final preferencesServiceProvider = Provider<PreferencesService>(
  (ref) => throw StateError('preferencesServiceProvider must be overridden'),
);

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

  double get mushafFontSize =>
      _store.getDouble(PreferenceKeys.mushafFontSize) ?? 26;

  Future<void> setMushafFontSize(double value) =>
      _store.setDouble(PreferenceKeys.mushafFontSize, value);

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

  String get muadhinId =>
      _store.getString(PreferenceKeys.muadhinId) ??
      AppConstants.defaultMuadhinId;

  Future<void> setMuadhinId(String value) =>
      _store.setString(PreferenceKeys.muadhinId, value);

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
