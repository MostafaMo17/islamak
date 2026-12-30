import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:sakina/core/constants/app_enums.dart';
import 'package:sakina/core/storage/preference_keys.dart';
import 'package:sakina/core/storage/preferences_service.dart';

import '../../helpers/test_environment.dart';

void main() {
  test('has calm defaults', () async {
    final p = await createTestPreferences();
    expect(p.themeMode, ThemeMode.system);
    expect(p.onboardingCompleted, isFalse);
    expect(p.selectedLanguage, 'ar');
    expect(p.mushafLastPage, 1);
    expect(p.calcMethod, CalcMethod.egyptian);
    expect(p.cityId, isNull);
    expect(p.gpsLat, isNull);
    expect(p.adhanEnabled(PrayerSlot.fajr), isTrue);
    expect(p.adhanEnabled(PrayerSlot.sunrise), isFalse);
    expect(p.prayerAdjustment(PrayerSlot.isha), 0);
  });

  test('every setting survives a restart', () async {
    final p = await createTestPreferences();
    await p.setThemeMode(ThemeMode.dark);
    await p.setOnboardingCompleted(true);
    await p.setActiveFontScale(1.2);
    await p.setSelectedLanguage('ar_EG');
    await p.setMushafLastPage(300);
    await p.setMushafReadingTheme(MushafReadingTheme.sepia);
    await p.setMushafFontSize(30);
    await p.setTafsirFontSize(20);
    await p.setAutoScrollSpeedIdx(3);
    await p.setKeepScreenOn(false);
    await p.setCityId(7);
    await p.setGpsLat(30.04);
    await p.setGpsLng(31.23);
    await p.setGpsCountryCode('EG');
    await p.setGpsLabel('القاهرة');
    await p.setCalcMethod(CalcMethod.ummAlQura);
    await p.setMadhab(AsrMadhab.hanafi);
    await p.setHijriOffsetDays(-1);
    await p.setMuadhin(Muadhin.afasy);
    await p.setShowDedication(false);
    await p.setRespectSilentMode(true);
    await p.setAdhkarAutoAdvance(false);
    await p.setReadingFontSize(28);
    await p.setPreAdhanEnabled(true);
    await p.setPreAdhanMinutes(15);
    await p.setTasbihHaptics(false);
    for (final slot in PrayerSlot.values) {
      await p.setPrayerAdjustment(slot, slot.index + 1);
      await p.setAdhanEnabled(slot, slot == PrayerSlot.sunrise);
    }

    final q = await PreferencesService.create();
    expect(q.themeMode, ThemeMode.dark);
    expect(q.onboardingCompleted, isTrue);
    expect(q.activeFontScale, 1.2);
    expect(q.selectedLanguage, 'ar_EG');
    expect(q.mushafLastPage, 300);
    expect(q.mushafReadingTheme, MushafReadingTheme.sepia);
    expect(q.mushafFontSize, 30);
    expect(q.tafsirFontSize, 20);
    expect(q.autoScrollSpeedIdx, 3);
    expect(q.keepScreenOn, isFalse);
    expect(q.cityId, 7);
    expect(q.gpsLat, 30.04);
    expect(q.gpsLng, 31.23);
    expect(q.gpsCountryCode, 'EG');
    expect(q.gpsLabel, 'القاهرة');
    expect(q.calcMethod, CalcMethod.ummAlQura);
    expect(q.madhab, AsrMadhab.hanafi);
    expect(q.hijriOffsetDays, -1);
    expect(q.muadhin, Muadhin.afasy);
    expect(q.showDedication, isFalse);
    expect(q.respectSilentMode, isTrue);
    expect(q.adhkarAutoAdvance, isFalse);
    expect(q.readingFontSize, 28);
    expect(q.preAdhanEnabled, isTrue);
    expect(q.preAdhanMinutes, 15);
    expect(q.tasbihHaptics, isFalse);
    for (final slot in PrayerSlot.values) {
      expect(q.prayerAdjustment(slot), slot.index + 1);
      expect(q.adhanEnabled(slot), slot == PrayerSlot.sunrise);
    }
  });

  test('exports only what was set, and restores exactly that', () async {
    final p = await createTestPreferences();
    await p.setThemeMode(ThemeMode.dark);
    await p.setCityId(27);
    final exported = p.exportAll();
    expect(exported, {
      PreferenceKeys.themeMode: 'dark',
      PreferenceKeys.cityId: 27,
    });
    await p.setCityId(1);
    await p.setMadhab(AsrMadhab.hanafi);
    await p.replaceAll(PreferencesService.validate(exported));
    expect(p.exportAll(), exported);
  });

  test('validation drops unknown keys and rejects wrong types', () {
    expect(
      PreferencesService.validate({
        'some.future.key': 1,
        PreferenceKeys.mushafFontSize: 30,
      }),
      {PreferenceKeys.mushafFontSize: 30.0},
    );
    expect(
      () => PreferencesService.validate({PreferenceKeys.cityId: 'قنا'}),
      throwsFormatException,
    );
  });

  test('clamps out-of-range values', () async {
    final p = await createTestPreferences();
    await p.setHijriOffsetDays(9);
    expect(p.hijriOffsetDays, 2);
    await p.setHijriOffsetDays(-9);
    expect(p.hijriOffsetDays, -2);
    await p.setPrayerAdjustment(PrayerSlot.fajr, 45);
    expect(p.prayerAdjustment(PrayerSlot.fajr), 30);
    await p.setPrayerAdjustment(PrayerSlot.fajr, -45);
    expect(p.prayerAdjustment(PrayerSlot.fajr), -30);
    await p.setMushafLastPage(0);
    expect(p.mushafLastPage, 1);
    await p.setMushafLastPage(9999);
    expect(p.mushafLastPage, 604);
  });

  test('null clears an optional value', () async {
    final p = await createTestPreferences();
    await p.setCityId(7);
    await p.setCityId(null);
    expect(p.cityId, isNull);
  });

  test('unknown stored values fall back to the default', () async {
    final p = await createTestPreferences({
      PreferenceKeys.themeMode: 'neon',
      PreferenceKeys.calcMethod: 'removed_method',
    });
    expect(p.themeMode, ThemeMode.system);
    expect(p.calcMethod, CalcMethod.egyptian);
  });
}
