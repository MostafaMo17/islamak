import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sakina/core/constants/quran_ref.dart';
import 'package:sakina/core/database/app_database.dart';
import 'package:sakina/core/utils/arabic_digits.dart';
import 'package:sakina/core/utils/clock.dart';
import 'package:sakina/features/quran/data/drift_quran_repository.dart';
import 'package:sakina/features/quran/domain/quran_models.dart';
import 'package:sakina/features/quran/domain/quran_repository.dart';

final quranRepositoryProvider = Provider<QuranRepository>(
  (ref) => DriftQuranRepository(
    ref.watch(appDatabaseProvider).quranDao,
    ref.watch(clockProvider),
  ),
);

final surahListProvider = FutureProvider<List<Surah>>(
  (ref) => ref.watch(quranRepositoryProvider).surahs(),
);

/// One Mushaf page at a time; pages leave memory when no longer shown.
final pageAyahsProvider = FutureProvider.autoDispose.family<List<Ayah>, int>(
  (ref, page) => ref.watch(quranRepositoryProvider).ayahsOnPage(page),
);

final quranSearchProvider = FutureProvider.autoDispose
    .family<List<AyahSearchHit>, String>(
      (ref, query) => ref.watch(quranRepositoryProvider).search(query),
    );

final ayahBookmarksProvider = StreamProvider<List<AyahBookmark>>(
  (ref) => ref.watch(quranRepositoryProvider).watchBookmarks(),
);

extension AyahFormat on Ayah {
  /// The text followed by its number between ornate brackets.
  String get textWithNumber =>
      '$textUthmani \uFD3F${'$number'.toArabicDigits()}\uFD3E';
}

/// Text of a passage with its ayah numbers, or `null` while it is not
/// completely available.
final quranPassageProvider = StreamProvider.autoDispose
    .family<String?, QuranRef>(
      (ref, passage) => ref
          .watch(quranRepositoryProvider)
          .watchPassage(passage)
          .map(
            (ayahs) => ayahs.length < passage.endAyah - passage.startAyah + 1
                ? null
                : ayahs.map((ayah) => ayah.textWithNumber).join(' '),
          ),
    );
