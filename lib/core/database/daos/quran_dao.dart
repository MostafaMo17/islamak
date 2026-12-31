import 'dart:math';

import 'package:drift/drift.dart';
import 'package:sakina/core/constants/quran_ref.dart';
import 'package:sakina/core/database/app_database.dart';
import 'package:sakina/core/database/fts_query.dart';
import 'package:sakina/core/database/tables/quran_tables.dart';

part 'quran_dao.g.dart';

@DriftAccessor(
  tables: [Surahs, Ayahs, TafsirEntries, AyahBookmarks],
  include: {'../tables/ayahs_fts.drift'},
)
class QuranDao extends DatabaseAccessor<AppDatabase> with _$QuranDaoMixin {
  QuranDao(super.attachedDatabase);

  Future<List<SurahRow>> allSurahs() =>
      (select(surahs)..orderBy([(t) => OrderingTerm(expression: t.id)])).get();

  Stream<List<SurahRow>> watchSurahs() => (select(
    surahs,
  )..orderBy([(t) => OrderingTerm(expression: t.id)])).watch();

  Future<List<AyahRow>> ayahsByPage(int page) =>
      (select(ayahs)
            ..where((t) => t.pageNumber.equals(page))
            ..orderBy([(t) => OrderingTerm(expression: t.id)]))
          .get();

  Future<List<SearchAyahsFtsResult>> search(
    String input, {
    int limit = 50,
  }) async {
    final query = buildFtsPrefixQuery(input);
    if (query == null) return const [];
    return searchAyahsFts(query, limit).get();
  }

  Stream<List<AyahRow>> watchPassage(QuranRef ref) =>
      (select(ayahs)
            ..where(
              (t) =>
                  t.surahId.equals(ref.surahId) &
                  t.ayahNumber.isBetweenValues(ref.startAyah, ref.endAyah),
            )
            ..orderBy([(t) => OrderingTerm(expression: t.ayahNumber)]))
          .watch();

  Future<TafsirRow?> tafsir({required String sourceId, required int ayahId}) =>
      (select(tafsirEntries)..where(
            (t) => t.sourceId.equals(sourceId) & t.ayahId.equals(ayahId),
          ))
          .getSingleOrNull();

  Stream<List<AyahBookmarkRow>> watchBookmarks() =>
      (select(ayahBookmarks)..orderBy([
            (t) =>
                OrderingTerm(expression: t.createdAt, mode: OrderingMode.desc),
          ]))
          .watch();

  Future<void> saveBookmark(AyahBookmarksCompanion bookmark) =>
      into(ayahBookmarks).insertOnConflictUpdate(bookmark);

  Future<void> deleteBookmark(String id) =>
      (delete(ayahBookmarks)..where((t) => t.id.equals(id))).go();

  Future<List<AyahRow>> ayahsOfSurah(int surahId) =>
      (select(ayahs)
            ..where((t) => t.surahId.equals(surahId))
            ..orderBy([(t) => OrderingTerm(expression: t.id)]))
          .get();

  Future<AyahRow?> ayahById(int id) =>
      (select(ayahs)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<AyahBookmarkRow?> bookmarkOf(int ayahId) => (select(
    ayahBookmarks,
  )..where((t) => t.ayahId.equals(ayahId))).getSingleOrNull();

  Future<int> countAyahs() => ayahs.count().getSingle();
  Future<int> countSurahs() => surahs.count().getSingle();

  /// The only way Quran text enters the database: replaces all of it and refills
  /// the search index, or changes nothing. Reports progress from 0 to 1.
  Future<void> replaceQuran(
    List<SurahsCompanion> surahRows,
    List<AyahsCompanion> ayahRows, {
    void Function(double progress)? onProgress,
  }) {
    return transaction(() async {
      await delete(ayahs).go();
      await delete(surahs).go();
      await batch((batch) => batch.insertAll(surahs, surahRows));
      await _insertInChunks(ayahs, ayahRows, (p) => onProgress?.call(p * 0.9));
      await customStatement(
        "INSERT INTO ayahs_fts(ayahs_fts) VALUES ('delete-all')",
      );
      await fillAyahsFts();
      onProgress?.call(1);
    });
  }

  Future<void> replaceTafsir(
    String sourceId,
    List<TafsirEntriesCompanion> rows, {
    void Function(double progress)? onProgress,
  }) {
    return transaction(() async {
      await (delete(
        tafsirEntries,
      )..where((t) => t.sourceId.equals(sourceId))).go();
      await _insertInChunks(tafsirEntries, rows, onProgress);
    });
  }

  /// Small batches leave room for other queries and for progress updates.
  Future<void> _insertInChunks<T extends Table, D>(
    TableInfo<T, D> table,
    List<Insertable<D>> rows,
    void Function(double progress)? onProgress,
  ) async {
    const size = 500;
    for (var start = 0; start < rows.length; start += size) {
      final end = min(start + size, rows.length);
      await batch((batch) => batch.insertAll(table, rows.sublist(start, end)));
      onProgress?.call(end / rows.length);
    }
  }
}
