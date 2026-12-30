import 'package:drift/drift.dart' show Value;
import 'package:sakina/core/constants/quran_ref.dart';
import 'package:sakina/core/database/app_database.dart';
import 'package:sakina/core/database/daos/quran_dao.dart';
import 'package:sakina/features/quran/domain/quran_models.dart';
import 'package:sakina/features/quran/domain/quran_repository.dart';
import 'package:uuid/uuid.dart';

class DriftQuranRepository implements QuranRepository {
  const DriftQuranRepository(this._dao, this._now);

  final QuranDao _dao;
  final DateTime Function() _now;

  @override
  Future<List<Surah>> surahs() async => [
    for (final row in await _dao.allSurahs())
      Surah(
        id: row.id,
        nameAr: row.nameAr,
        revelationType: row.revelationType,
        ayahCount: row.ayahCount,
        startPage: row.startPage,
      ),
  ];

  @override
  Future<List<Ayah>> ayahsOnPage(int page) async => [
    for (final row in await _dao.ayahsByPage(page)) _toAyah(row),
  ];

  @override
  Stream<List<Ayah>> watchPassage(QuranRef passage) =>
      _dao.watchPassage(passage).map((rows) => rows.map(_toAyah).toList());

  @override
  Future<List<AyahSearchHit>> search(String query) async => [
    for (final row in await _dao.search(query))
      AyahSearchHit(ayah: _toAyah(row.ayahs), surahNameAr: row.surahNameAr),
  ];

  @override
  Future<String?> tafsir({
    required String sourceId,
    required int ayahId,
  }) async =>
      (await _dao.tafsir(sourceId: sourceId, ayahId: ayahId))?.textContent;

  @override
  Stream<List<AyahBookmark>> watchBookmarks() => _dao.watchBookmarks().map(
    (rows) => [
      for (final row in rows)
        AyahBookmark(
          id: row.id,
          ayahId: row.ayahId,
          surahId: row.surahId,
          page: row.pageNumber,
          createdAt: row.createdAt,
          colorTag: row.colorTag,
          note: row.note,
        ),
    ],
  );

  @override
  Future<void> addBookmark(Ayah ayah, {String? colorTag, String? note}) =>
      _dao.saveBookmark(
        AyahBookmarksCompanion.insert(
          id: const Uuid().v4(),
          ayahId: ayah.id,
          surahId: ayah.surahId,
          pageNumber: ayah.page,
          colorTag: Value(colorTag),
          note: Value(note),
          createdAt: _now(),
        ),
      );

  @override
  Future<void> removeBookmark(String id) => _dao.deleteBookmark(id);

  static Ayah _toAyah(AyahRow row) => Ayah(
    id: row.id,
    surahId: row.surahId,
    number: row.ayahNumber,
    page: row.pageNumber,
    juz: row.juzNumber,
    textUthmani: row.textUthmani,
  );
}
