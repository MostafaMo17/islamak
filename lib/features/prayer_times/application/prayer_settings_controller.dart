import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sakina/core/constants/app_enums.dart';
import 'package:sakina/core/storage/preferences_service.dart';
import 'package:sakina/features/prayer_times/domain/city.dart';
import 'package:sakina/features/prayer_times/domain/prayer_settings.dart';

final prayerSettingsControllerProvider =
    NotifierProvider<PrayerSettingsController, PrayerSettings>(
      PrayerSettingsController.new,
    );

class PrayerSettingsController extends Notifier<PrayerSettings> {
  @override
  PrayerSettings build() => _read(ref.watch(preferencesServiceProvider));

  /// Also adopts the method used in that city's country.
  Future<void> selectCity(City city) => _save((p) async {
    await p.setCityId(city.id);
    await p.setCalcMethod(city.defaultCalcMethod);
  });

  /// Keeps the current method when [calcMethod] is `null`.
  Future<void> useGpsLocation(
    PrayerLocation location, {
    CalcMethod? calcMethod,
  }) => _save((p) async {
    if (calcMethod != null) await p.setCalcMethod(calcMethod);
    await p.setGpsLat(location.latitude);
    await p.setGpsLng(location.longitude);
    await p.setGpsCountryCode(location.countryCode);
    await p.setGpsLabel(location.label);
    await p.setCityId(null);
  });

  Future<void> setCalcMethod(CalcMethod method) =>
      _save((p) => p.setCalcMethod(method));

  Future<void> setMadhab(AsrMadhab madhab) => _save((p) => p.setMadhab(madhab));

  Future<void> setHijriOffsetDays(int days) =>
      _save((p) => p.setHijriOffsetDays(days));

  Future<void> setAdjustment(PrayerSlot slot, int minutes) =>
      _save((p) => p.setPrayerAdjustment(slot, minutes));

  /// Clears every manual minute and Hijri correction. Keeps the location,
  /// method and madhab.
  Future<void> resetOffsets() => _save((p) async {
    for (final slot in PrayerSlot.values) {
      await p.setPrayerAdjustment(slot, 0);
    }
    await p.setHijriOffsetDays(0);
  });

  Future<void> _save(Future<void> Function(PreferencesService) write) async {
    final preferences = ref.read(preferencesServiceProvider);
    await write(preferences);
    if (ref.mounted) state = _read(preferences);
  }

  static PrayerSettings _read(PreferencesService p) {
    final latitude = p.gpsLat;
    final longitude = p.gpsLng;
    return PrayerSettings(
      calcMethod: p.calcMethod,
      madhab: p.madhab,
      hijriOffsetDays: p.hijriOffsetDays,
      adjustments: {
        for (final slot in PrayerSlot.values) slot: p.prayerAdjustment(slot),
      },
      cityId: p.cityId,
      gpsLocation: latitude == null || longitude == null
          ? null
          : PrayerLocation(
              latitude: latitude,
              longitude: longitude,
              countryCode: p.gpsCountryCode,
              label: p.gpsLabel,
            ),
    );
  }
}
