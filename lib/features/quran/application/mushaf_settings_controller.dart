import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sakina/core/constants/app_enums.dart';
import 'package:sakina/core/storage/preferences_service.dart';

final class MushafSettings {
  const MushafSettings({
    required this.lastPage,
    required this.readingTheme,
    required this.readingMode,
    required this.fontSize,
    required this.tafsirFontSize,
    required this.autoScrollSpeedIdx,
    required this.keepScreenOn,
    required this.printedPages,
  });

  final int lastPage;
  final MushafReadingTheme readingTheme;
  final MushafReadingMode readingMode;
  final double fontSize;
  final double tafsirFontSize;
  final int autoScrollSpeedIdx;
  final bool keepScreenOn;

  /// Shows the lines of the printed Mushaf, sized to fit the screen. Otherwise
  /// the text of a page flows in [fontSize].
  final bool printedPages;
}

final mushafSettingsControllerProvider =
    NotifierProvider<MushafSettingsController, MushafSettings>(
      MushafSettingsController.new,
    );

class MushafSettingsController extends Notifier<MushafSettings> {
  @override
  MushafSettings build() => _read(ref.watch(preferencesServiceProvider));

  Future<void> setLastPage(int page) => _save((p) => p.setMushafLastPage(page));

  Future<void> setReadingTheme(MushafReadingTheme theme) =>
      _save((p) => p.setMushafReadingTheme(theme));

  Future<void> setReadingMode(MushafReadingMode mode) =>
      _save((p) => p.setMushafReadingMode(mode));

  Future<void> setFontSize(double size) =>
      _save((p) => p.setMushafFontSize(size));

  Future<void> setTafsirFontSize(double size) =>
      _save((p) => p.setTafsirFontSize(size));

  Future<void> setAutoScrollSpeedIdx(int index) =>
      _save((p) => p.setAutoScrollSpeedIdx(index));

  Future<void> setKeepScreenOn(bool enabled) =>
      _save((p) => p.setKeepScreenOn(enabled));

  Future<void> setPrintedPages(bool enabled) =>
      _save((p) => p.setMushafPrintedPages(enabled));

  Future<void> _save(Future<void> Function(PreferencesService) write) async {
    final preferences = ref.read(preferencesServiceProvider);
    await write(preferences);
    if (ref.mounted) state = _read(preferences);
  }

  static MushafSettings _read(PreferencesService p) => MushafSettings(
    lastPage: p.mushafLastPage,
    readingTheme: p.mushafReadingTheme,
    readingMode: p.mushafReadingMode,
    fontSize: p.mushafFontSize,
    tafsirFontSize: p.tafsirFontSize,
    autoScrollSpeedIdx: p.autoScrollSpeedIdx,
    keepScreenOn: p.keepScreenOn,
    printedPages: p.mushafPrintedPages,
  );
}
