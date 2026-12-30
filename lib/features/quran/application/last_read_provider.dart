import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sakina/features/quran/application/mushaf_settings_controller.dart';
import 'package:sakina/features/quran/application/quran_providers.dart';

/// Where the user stopped reading. The name is `null` until the Quran has been
/// imported.
typedef LastRead = ({int page, String? surahName});

final lastReadProvider = FutureProvider.autoDispose<LastRead>((ref) async {
  final page = ref.watch(
    mushafSettingsControllerProvider.select((s) => s.lastPage),
  );
  final ayahs = await ref.watch(pageAyahsProvider(page).future);
  final surahs = await ref.watch(surahsProvider.future);
  return (page: page, surahName: surahs[ayahs.firstOrNull?.surahId]?.nameAr);
});
