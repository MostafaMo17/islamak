import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sakina/core/constants/app_enums.dart';
import 'package:sakina/core/error/app_failure.dart';
import 'package:sakina/core/error/result.dart';
import 'package:sakina/core/services/adhan_scheduler_service.dart';
import 'package:sakina/features/prayer_times/application/adhan_settings_controller.dart';

/// What Android allows, or `null` where there is no native side. Read again
/// every time the user comes back, for example from the Android settings.
final adhanPermissionsProvider = FutureProvider.autoDispose<AdhanPermissions?>((
  ref,
) async {
  final lifecycle = AppLifecycleListener(onResume: ref.invalidateSelf);
  ref.onDispose(lifecycle.dispose);
  final status = await ref
      .watch(adhanSchedulerServiceProvider)
      .getPermissionStatus();
  return status.valueOrNull;
});

/// Which voices can be played, or `null` where there is no native side.
final adhanVoicesProvider = FutureProvider.autoDispose<AdhanVoices?>(
  (ref) async =>
      (await ref.watch(adhanSchedulerServiceProvider).getAvailableVoices())
          .valueOrNull,
);

/// The voice that is being previewed. Stops when the last listener leaves.
final adhanPreviewProvider =
    NotifierProvider.autoDispose<AdhanPreviewController, Muadhin?>(
      AdhanPreviewController.new,
    );

class AdhanPreviewController extends Notifier<Muadhin?> {
  @override
  Muadhin? build() {
    final service = ref.watch(adhanSchedulerServiceProvider);
    final subscription = service.previewStopped.listen((_) => state = null);
    ref.onDispose(() {
      subscription.cancel();
      service.stopPreview();
    });
    return null;
  }

  /// Plays [muadhin], or stops when it is already playing.
  Future<void> toggle(Muadhin muadhin) async {
    final service = ref.read(adhanSchedulerServiceProvider);
    if (state == muadhin) {
      state = null;
      await service.stopPreview();
      return;
    }
    // Starting a preview first ends the one before, which clears the state.
    final result = await service.previewAdhan(muadhin);
    if (ref.mounted) state = result.isOk ? muadhin : null;
  }
}

/// Imports and removes the user's own sound.
final customAdhanProvider = Provider<CustomAdhanActions>(
  CustomAdhanActions.new,
);

class CustomAdhanActions {
  const CustomAdhanActions(this._ref);

  final Ref _ref;

  /// Selects the new sound right away. Returns what went wrong, or `null`.
  Future<AppFailure?> pick() async {
    final result = await _ref
        .read(adhanSchedulerServiceProvider)
        .pickCustomAdhanAudio();
    _ref.invalidate(adhanVoicesProvider);
    switch (result) {
      case Ok(value: final _?):
        await _ref
            .read(adhanSettingsControllerProvider.notifier)
            .setMuadhin(Muadhin.custom);
        return null;
      case Ok():
        return null;
      case Err(:final failure):
        return failure;
    }
  }

  Future<void> clear() async {
    await _ref.read(adhanSchedulerServiceProvider).clearCustomAdhanAudio();
    _ref.invalidate(adhanVoicesProvider);
    final settings = _ref.read(adhanSettingsControllerProvider);
    if (settings.muadhin == Muadhin.custom) {
      await _ref
          .read(adhanSettingsControllerProvider.notifier)
          .setMuadhin(Muadhin.abdelbasset);
    }
  }
}
