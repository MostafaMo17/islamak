import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sakina/core/constants/app_enums.dart';
import 'package:sakina/core/services/adhan_scheduler_service.dart';
import 'package:sakina/core/storage/preferences_service.dart';
import 'package:sakina/features/prayer_times/domain/prayer_settings.dart';

final adhanSettingsControllerProvider =
    NotifierProvider<AdhanSettingsController, AdhanSettings>(
      AdhanSettingsController.new,
    );

class AdhanSettingsController extends Notifier<AdhanSettings> {
  @override
  AdhanSettings build() {
    final preferences = ref.watch(preferencesServiceProvider);
    if (!preferences.hasMuadhin) unawaited(_chooseFirstVoice(preferences));
    return _read(preferences);
  }

  /// New users begin with the best voice that this build contains. Whoever used the
  /// app before keeps the voice they have been hearing.
  Future<void> _chooseFirstVoice(PreferencesService preferences) async {
    final voice = preferences.onboardingCompleted
        ? preferences.muadhin
        : await _standardVoice();
    if (voice == null || !ref.mounted || preferences.hasMuadhin) return;
    await setMuadhin(voice);
  }

  /// `null` where there is no native side.
  Future<Muadhin?> _standardVoice() async =>
      (await ref.read(adhanSchedulerServiceProvider).getAvailableVoices())
          .valueOrNull
          ?.standard;

  /// For when the chosen voice has lost its file.
  Future<void> useStandardVoice() async =>
      setMuadhin(await _standardVoice() ?? Muadhin.aaqib);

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
