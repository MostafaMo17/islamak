import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/storage/preferences_service.dart';

final themeModeControllerProvider =
    NotifierProvider<ThemeModeController, ThemeMode>(ThemeModeController.new);

class ThemeModeController extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ref.watch(preferencesServiceProvider).themeMode;

  Future<void> select(ThemeMode mode) {
    state = mode;
    return ref.read(preferencesServiceProvider).setThemeMode(mode);
  }
}

final fontScaleControllerProvider =
    NotifierProvider<FontScaleController, double>(FontScaleController.new);

/// In-app text scale, applied on top of the system accessibility scale.
class FontScaleController extends Notifier<double> {
  @override
  double build() => ref.watch(preferencesServiceProvider).activeFontScale;

  Future<void> select(double scale) async {
    final preferences = ref.read(preferencesServiceProvider);
    await preferences.setActiveFontScale(scale);
    state = preferences.activeFontScale;
  }
}
