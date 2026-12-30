import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sakina/core/storage/preferences_service.dart';

/// Whether the dedication opens the app. Takes effect at the next launch.
final dedicationSettingProvider =
    NotifierProvider<DedicationSettingController, bool>(
      DedicationSettingController.new,
    );

class DedicationSettingController extends Notifier<bool> {
  @override
  bool build() => ref.watch(preferencesServiceProvider).showDedication;

  Future<void> set(bool isShown) {
    state = isShown;
    return ref.read(preferencesServiceProvider).setShowDedication(isShown);
  }
}
