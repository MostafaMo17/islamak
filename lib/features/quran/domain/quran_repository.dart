import 'package:sakina/core/constants/app_enums.dart';
import 'package:sakina/core/constants/quran_ref.dart';
import 'package:sakina/features/quran/domain/quran_models.dart';
import 'package:sakina/features/quran/domain/tafsir_source.dart';

abstract interface class QuranRepository {
  Future<List<Surah>> surahs();
  Future<List<Ayah>> ayahsOnPage(int page);
  Future<List<Ayah>> ayahsOfSurah(int surahId);
  Future<Ayah?> ayah(int id);

  /// Emits again when the Quran data is imported.
  Stream<List<Ayah>> watchPassage(QuranRef passage);

  /// Ignores tashkeel and spelling variants; the last word may be incomplete.
  Future<List<AyahSearchHit>> search(String query);

  /// `null` when that tafsir is not available.
  Future<TafsirText?> tafsir({required String sourceId, required int ayahId});

  /// The additional tafsirs, without the bundled one.
  Stream<List<TafsirSource>> watchTafsirPacks();
  Future<void> deleteTafsirPack(String id);

  Stream<List<AyahBookmark>> watchBookmarks();

  /// Adds a bookmark, or changes the tag and note of the existing one.
  Future<void> saveBookmark(
    Ayah ayah, {
    required BookmarkTag tag,
    String? note,
  });
  Future<void> removeBookmark(String id);
}
