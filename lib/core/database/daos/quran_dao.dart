import 'dart:math';

import 'package:drift/drift.dart';
import 'package:sakina/core/constants/quran_ref.dart';
import 'package:sakina/core/database/app_database.dart';
import 'package:sakina/core/database/fts_query.dart';
import 'package:sakina/core/database/tables/quran_tables.dart';

part 'quran_dao.g.dart';

@DriftAccessor(
  tables: [Surahs, Ayahs, TafsirEntries, TafsirPacks, AyahBookmarks],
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

  /// The row with the text, and the last ayah that it explains.
  Future<({TafsirRow row, int lastAyahId})?> tafsir({
    required String sourceId,
    required int ayahId,
  }) async {
    Future<TafsirRow?> rowOf(int id) =>
        (select(tafsirEntries)
              ..where((t) => t.sourceId.equals(sourceId) & t.ayahId.equals(id)))
            .getSingleOrNull();
    final own = await rowOf(ayahId);
    final first = own?.sameAsAyahId;
    final row = first == null ? own : await rowOf(first);
    if (row == null) return null;
    final last = tafsirEntries.ayahId.max();
    final query = selectOnly(tafsirEntries)
      ..addColumns([last])
      ..where(
        tafsirEntries.sourceId.equals(sourceId) &
            tafsirEntries.ayahId.isBetweenValues(row.ayahId, row.ayahId + 999) &
            tafsirEntries.sameAsAyahId.equals(row.ayahId),
      );
    final lastAyahId = (await query.getSingle()).read(last) ?? row.ayahId;
    return (row: row, lastAyahId: lastAyahId);
  }

  Stream<List<TafsirPackRow>> watchTafsirPacks() => (select(
    tafsirPacks,
  )..orderBy([(t) => OrderingTerm(expression: t.installedAt)])).watch();

  Future<void> deleteTafsirPack(String sourceId) async {
    await transaction(() async {
      await (delete(
        tafsirPacks,
      )..where((t) => t.sourceId.equals(sourceId))).go();
      await (delete(
        tafsirEntries,
      )..where((t) => t.sourceId.equals(sourceId))).go();
    });
    try {
      // Otherwise the file keeps its size, and deleting would free nothing.
      await customStatement('VACUUM');
    } on Exception {
      // Needs some free space itself. SQLite uses the gap for other content.
    }
  }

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

  /// Replaces one tafsir and leaves the others alone. All or nothing. [pack] is
  /// its entry in the list of additional ones.
  Future<void> replaceTafsir(
    String sourceId,
    List<TafsirEntriesCompanion> rows, {
    TafsirPacksCompanion? pack,
    void Function(double progress)? onProgress,
  }) {
    return transaction(() async {
      await (delete(
        tafsirEntries,
      )..where((t) => t.sourceId.equals(sourceId))).go();
      await _insertInChunks(tafsirEntries, rows, onProgress);
      if (pack != null) await into(tafsirPacks).insertOnConflictUpdate(pack);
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
