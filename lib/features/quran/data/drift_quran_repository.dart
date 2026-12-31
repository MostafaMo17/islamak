import 'package:drift/drift.dart' show Value;
import 'package:sakina/core/constants/app_enums.dart';
import 'package:sakina/core/constants/quran_ref.dart';
import 'package:sakina/core/database/app_database.dart';
import 'package:sakina/core/database/daos/quran_dao.dart';
import 'package:sakina/features/quran/domain/quran_models.dart';
import 'package:sakina/features/quran/domain/quran_repository.dart';
import 'package:sakina/features/quran/domain/tafsir_source.dart';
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
  Future<List<Ayah>> ayahsOfSurah(int surahId) async => [
    for (final row in await _dao.ayahsOfSurah(surahId)) _toAyah(row),
  ];

  @override
  Future<Ayah?> ayah(int id) async {
    final row = await _dao.ayahById(id);
    return row == null ? null : _toAyah(row);
  }

  @override
  Stream<List<Ayah>> watchPassage(QuranRef passage) =>
      _dao.watchPassage(passage).map((rows) => rows.map(_toAyah).toList());

  @override
  Future<List<AyahSearchHit>> search(String query) async => [
    for (final row in await _dao.search(query))
      AyahSearchHit(ayah: _toAyah(row.ayahs), surahNameAr: row.surahNameAr),
  ];

  @override
  Future<TafsirText?> tafsir({
    required String sourceId,
    required int ayahId,
  }) async {
    final found = await _dao.tafsir(sourceId: sourceId, ayahId: ayahId);
    return found == null
        ? null
        : (
            text: found.row.textContent,
            firstAyah: found.row.ayahId % 1000,
            lastAyah: found.lastAyahId % 1000,
          );
  }

  @override
  Stream<List<TafsirSource>> watchTafsirPacks() => _dao.watchTafsirPacks().map(
    (rows) => [
      for (final row in rows)
        TafsirSource(
          id: row.sourceId,
          nameAr: row.nameAr,
          storedBytes: row.storedBytes,
        ),
    ],
  );

  @override
  Future<void> deleteTafsirPack(String id) => _dao.deleteTafsirPack(id);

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
          tag: enumFromKey(BookmarkTag.values, row.colorTag, BookmarkTag.gold),
          note: row.note,
        ),
    ],
  );

  @override
  Future<void> saveBookmark(
    Ayah ayah, {
    required BookmarkTag tag,
    String? note,
  }) async {
    final existing = await _dao.bookmarkOf(ayah.id);
    await _dao.saveBookmark(
      AyahBookmarksCompanion.insert(
        id: existing?.id ?? const Uuid().v4(),
        ayahId: ayah.id,
        surahId: ayah.surahId,
        pageNumber: ayah.page,
        colorTag: Value(tag.key),
        note: Value(note),
        createdAt: existing?.createdAt ?? _now(),
      ),
    );
  }

  @override
  Future<void> removeBookmark(String id) => _dao.deleteBookmark(id);

  static Ayah _toAyah(AyahRow row) => Ayah(
    id: row.id,
    surahId: row.surahId,
    number: row.ayahNumber,
    page: row.pageNumber,
    juz: row.juzNumber,
    hizb: row.hizbNumber,
    // Printed line breaks are stored as newlines, see DATA_SCHEMA.md.
    textUthmani: row.textUthmani.replaceAll('\n', ' ').trim(),
    printedText: row.textUthmani,
  );
}
