import 'package:drift/drift.dart';
import 'package:sakina/core/constants/app_enums.dart';
import 'package:sakina/core/database/stored_enum_converter.dart';

@DataClassName('SurahRow')
class Surahs extends Table {
  /// 1-114.
  IntColumn get id => integer()();
  TextColumn get nameAr => text()();
  TextColumn get nameNormalized => text()();
  TextColumn get nameEn => text()();
  TextColumn get revelationType =>
      text().map(const StoredEnumConverter(RevelationType.values))();
  IntColumn get ayahCount => integer()();
  IntColumn get startPage => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('AyahRow')
@TableIndex(name: 'ayahs_page', columns: {#pageNumber})
@TableIndex(name: 'ayahs_juz', columns: {#juzNumber})
class Ayahs extends Table {
  /// `surahId * 1000 + ayahNumber`, see `ayahIdOf`. Never changes, whatever file
  /// the text came from.
  IntColumn get id => integer()();
  IntColumn get surahId => integer().references(Surahs, #id)();
  IntColumn get ayahNumber => integer()();
  IntColumn get pageNumber => integer()();
  IntColumn get juzNumber => integer()();
  IntColumn get hizbNumber => integer()();
  TextColumn get textUthmani => text()();

  /// Search text, see `ArabicNormalizer`.
  TextColumn get textNormalized => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {surahId, ayahNumber},
  ];
}

@DataClassName('TafsirRow')
class TafsirEntries extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// `muyassar`, later `saadi`, `ibn_kathir`.
  TextColumn get sourceId => text()();
  IntColumn get ayahId => integer()();
  TextColumn get textContent => text()();
  TextColumn get textNormalized => text()();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {sourceId, ayahId},
  ];
}

@DataClassName('AyahBookmarkRow')
class AyahBookmarks extends Table {
  /// UUID, so that backups from two devices can be merged.
  TextColumn get id => text()();

  /// Not foreign keys: restoring a backup must work before the Quran text has
  /// been imported.
  IntColumn get ayahId => integer()();
  IntColumn get surahId => integer()();
  IntColumn get pageNumber => integer()();
  TextColumn get colorTag => text().nullable()();
  TextColumn get note => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
