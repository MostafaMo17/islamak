import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sakina/core/constants/app_enums.dart';
import 'package:sakina/core/storage/preferences_service.dart';
import 'package:sakina/features/prayer_times/domain/prayer_settings.dart';

final adhanSettingsControllerProvider =
    NotifierProvider<AdhanSettingsController, AdhanSettings>(
      AdhanSettingsController.new,
    );

class AdhanSettingsController extends Notifier<AdhanSettings> {
  @override
  AdhanSettings build() => _read(ref.watch(preferencesServiceProvider));

  Future<void> setMuadhin(Muadhin muadhin) =>
      _save((p) => p.setMuadhin(muadhin));

  Future<void> setAdhanEnabled(PrayerSlot slot, bool enabled) =>
      _save((p) => p.setAdhanEnabled(slot, enabled));

  Future<void> setPreAdhanEnabled(bool enabled) =>
      _save((p) => p.setPreAdhanEnabled(enabled));

  Future<void> setPreAdhanMinutes(int minutes) =>
      _save((p) => p.setPreAdhanMinutes(minutes));

  Future<void> setRespectSilentMode(bool enabled) =>
      _save((p) => p.setRespectSilentMode(enabled));

  Future<void> _save(Future<void> Function(PreferencesService) write) async {
    final preferences = ref.read(preferencesServiceProvider);
    await write(preferences);
    if (ref.mounted) state = _read(preferences);
  }

  static AdhanSettings _read(PreferencesService p) => AdhanSettings(
    muadhin: p.muadhin,
    enabledSlots: PrayerSlot.values.where(p.adhanEnabled).toSet(),
    preAdhanEnabled: p.preAdhanEnabled,
    preAdhanMinutes: p.preAdhanMinutes,
    respectSilentMode: p.respectSilentMode,
  );
}
