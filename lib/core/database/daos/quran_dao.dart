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

  /// The only way Quran text enters the database. Upserts, so bookmarks that
  /// point at existing ayahs survive a corrected text.
  Future<void> importQuran(
    List<SurahsCompanion> surahRows,
    List<AyahsCompanion> ayahRows,
  ) {
    return transaction(() async {
      await batch((batch) {
        batch
          ..insertAllOnConflictUpdate(surahs, surahRows)
          ..insertAllOnConflictUpdate(ayahs, ayahRows);
      });
      await customStatement(
        "INSERT INTO ayahs_fts(ayahs_fts) VALUES ('delete-all')",
      );
      await fillAyahsFts();
    });
  }

  Future<void> replaceTafsir(
    String sourceId,
    List<TafsirEntriesCompanion> rows,
  ) {
    return transaction(() async {
      await (delete(
        tafsirEntries,
      )..where((t) => t.sourceId.equals(sourceId))).go();
      await batch((batch) => batch.insertAll(tafsirEntries, rows));
    });
  }
}
