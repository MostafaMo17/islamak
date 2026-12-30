import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sakina/core/constants/app_enums.dart';
import 'package:sakina/core/constants/quran_ref.dart';
import 'package:sakina/core/database/app_database.dart';
import 'package:sakina/core/utils/arabic_normalizer.dart';
import 'package:sakina/core/utils/ayah_mark.dart';
import 'package:sakina/core/utils/clock.dart';
import 'package:sakina/features/quran/application/quran_library_controller.dart';
import 'package:sakina/features/quran/data/drift_quran_repository.dart';
import 'package:sakina/features/quran/domain/quran_models.dart';
import 'package:sakina/features/quran/domain/quran_repository.dart';

final quranRepositoryProvider = Provider<QuranRepository>(
  (ref) => DriftQuranRepository(
    ref.watch(appDatabaseProvider).quranDao,
    ref.watch(clockProvider),
  ),
);

/// The repository, for content that changes with an import.
QuranRepository _content(Ref ref) {
  ref.watch(quranRevisionProvider);
  return ref.watch(quranRepositoryProvider);
}

/// By surah number.
final surahsProvider = FutureProvider<Map<int, Surah>>((ref) async {
  final surahs = await _content(ref).surahs();
  return {for (final surah in surahs) surah.id: surah};
});

/// One Mushaf page at a time; pages leave memory when no longer shown.
final pageAyahsProvider = FutureProvider.autoDispose.family<List<Ayah>, int>(
  (ref, page) => _content(ref).ayahsOnPage(page),
);

final surahAyahsProvider = FutureProvider.autoDispose.family<List<Ayah>, int>(
  (ref, surahId) => _content(ref).ayahsOfSurah(surahId),
);

final quranSearchProvider = FutureProvider.autoDispose
    .family<List<AyahSearchHit>, String>(
      (ref, query) => _content(ref).search(query),
    );

final tafsirProvider = FutureProvider.autoDispose.family<String?, int>(
  (ref, ayahId) => _content(ref).tafsir(sourceId: 'muyassar', ayahId: ayahId),
);

final ayahBookmarksProvider = StreamProvider<List<AyahBookmark>>(
  (ref) => ref.watch(quranRepositoryProvider).watchBookmarks(),
);

/// The colour tag of every bookmarked ayah, to tint its number in the Mushaf.
final bookmarkTagsProvider = Provider<Map<int, BookmarkTag>>(
  (ref) => {
    for (final bookmark
        in ref.watch(ayahBookmarksProvider).value ?? const <AyahBookmark>[])
      bookmark.ayahId: bookmark.tag,
  },
);

/// The basmala as the imported data writes it, for the head of a surah. It is
/// ayah 1 of surah 1, so the app never contains its own copy.
final basmalaProvider = FutureProvider<String?>(
  (ref) async => (await _content(ref).ayah(ayahIdOf(1, 1)))?.textUthmani,
);

/// Whether to show the basmala above [first]. Not for surah 1, where it is an
/// ayah, not for surah 9, and not when the file already has it in the text.
bool needsBasmala(Ayah first, String basmala) =>
    first.number == 1 &&
    first.surahId != 1 &&
    first.surahId != 9 &&
    !ArabicNormalizer.normalize(first.textUthmani)
        .startsWith(ArabicNormalizer.normalize(basmala));

extension AyahFormat on Ayah {
  /// For the Quran font. The number never stands alone on a line.
  String get textWithNumber => '$textUthmani\u00A0${ayahMark(number)}';
}

/// Text of a passage with its ayah numbers, for the Quran font, or `null` while
/// it is not completely available.
final quranPassageProvider = StreamProvider.autoDispose
    .family<String?, QuranRef>((ref, passage) {
      // Starts the import of a bundled file, if there is one.
      ref.watch(quranRevisionProvider);
      return ref
          .watch(quranRepositoryProvider)
          .watchPassage(passage)
          .map(
            (ayahs) => ayahs.length < passage.endAyah - passage.startAyah + 1
                ? null
                : ayahs.map((ayah) => ayah.textWithNumber).join(' '),
          );
    });
