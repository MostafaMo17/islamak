import 'package:sakina/core/constants/quran_ref.dart';
import 'package:sakina/features/quran/domain/quran_models.dart';

abstract interface class QuranRepository {
  Future<List<Surah>> surahs();
  Future<List<Ayah>> ayahsOnPage(int page);

  /// Emits again when the Quran data is imported.
  Stream<List<Ayah>> watchPassage(QuranRef passage);

  /// Ignores tashkeel and spelling variants; the last word may be incomplete.
  Future<List<AyahSearchHit>> search(String query);

  /// `null` when that tafsir is not bundled.
  Future<String?> tafsir({required String sourceId, required int ayahId});

  Stream<List<AyahBookmark>> watchBookmarks();
  Future<void> addBookmark(Ayah ayah, {String? colorTag, String? note});
  Future<void> removeBookmark(String id);
}
