// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'quran_dao.dart';

// ignore_for_file: type=lint
mixin _$QuranDaoMixin on DatabaseAccessor<AppDatabase> {
  AyahsFts get ayahsFts => attachedDatabase.ayahsFts;
  $SurahsTable get surahs => attachedDatabase.surahs;
  $AyahsTable get ayahs => attachedDatabase.ayahs;
  $TafsirEntriesTable get tafsirEntries => attachedDatabase.tafsirEntries;
  $TafsirPacksTable get tafsirPacks => attachedDatabase.tafsirPacks;
  $AyahBookmarksTable get ayahBookmarks => attachedDatabase.ayahBookmarks;
  Future<int> fillAyahsFts() {
    return customInsert(
      'INSERT INTO ayahs_fts ("rowid", text_normalized, surah_name_normalized) SELECT ayahs.id, ayahs.text_normalized, surahs.name_normalized FROM ayahs INNER JOIN surahs ON surahs.id = ayahs.surah_id',
      variables: [],
      updates: {this.ayahsFts},
    );
  }

  Selectable<SearchAyahsFtsResult> searchAyahsFts(
    String query,
    int maxResults,
  ) {
    return customSelect(
      'SELECT"ayahs"."id" AS "nested_0.id", "ayahs"."surah_id" AS "nested_0.surah_id", "ayahs"."ayah_number" AS "nested_0.ayah_number", "ayahs"."page_number" AS "nested_0.page_number", "ayahs"."juz_number" AS "nested_0.juz_number", "ayahs"."hizb_number" AS "nested_0.hizb_number", "ayahs"."text_uthmani" AS "nested_0.text_uthmani", "ayahs"."text_normalized" AS "nested_0.text_normalized", surahs.name_ar AS surah_name_ar FROM ayahs_fts INNER JOIN ayahs ON ayahs.id = ayahs_fts."rowid" INNER JOIN surahs ON surahs.id = ayahs.surah_id WHERE ayahs_fts MATCH ?1 ORDER BY bm25(ayahs_fts, 10.0, 1.0), ayahs.id LIMIT ?2',
      variables: [Variable<String>(query), Variable<int>(maxResults)],
      readsFrom: {this.surahs, this.ayahsFts, this.ayahs},
    ).asyncMap(
      (QueryRow row) async => SearchAyahsFtsResult(
        ayahs: await this.ayahs.mapFromRow(row, tablePrefix: 'nested_0'),
        surahNameAr: row.read<String>('surah_name_ar'),
      ),
    );
  }

  QuranDaoManager get managers => QuranDaoManager(this);
}

class QuranDaoManager {
  final _$QuranDaoMixin _db;
  QuranDaoManager(this._db);
  $AyahsFtsTableManager get ayahsFts =>
      $AyahsFtsTableManager(_db.attachedDatabase, _db.ayahsFts);
  $$SurahsTableTableManager get surahs =>
      $$SurahsTableTableManager(_db.attachedDatabase, _db.surahs);
  $$AyahsTableTableManager get ayahs =>
      $$AyahsTableTableManager(_db.attachedDatabase, _db.ayahs);
  $$TafsirEntriesTableTableManager get tafsirEntries =>
      $$TafsirEntriesTableTableManager(_db.attachedDatabase, _db.tafsirEntries);
  $$TafsirPacksTableTableManager get tafsirPacks =>
      $$TafsirPacksTableTableManager(_db.attachedDatabase, _db.tafsirPacks);
  $$AyahBookmarksTableTableManager get ayahBookmarks =>
      $$AyahBookmarksTableTableManager(_db.attachedDatabase, _db.ayahBookmarks);
}

class SearchAyahsFtsResult {
  final AyahRow ayahs;
  final String surahNameAr;
  SearchAyahsFtsResult({required this.ayahs, required this.surahNameAr});
}
