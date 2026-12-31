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

  /// `muyassar`, or the id of a [TafsirPacks] row.
  TextColumn get sourceId => text()();
  IntColumn get ayahId => integer()();

  /// Empty when [sameAsAyahId] is set.
  TextColumn get textContent => text()();

  /// Empty for packs, which are not searched.
  TextColumn get textNormalized => text()();

  /// The first ayah of a passage that is explained as a whole. Its row has the
  /// text, which would otherwise be stored for every ayah. Since schema version 3.
  IntColumn get sameAsAyahId => integer().nullable()();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {sourceId, ayahId},
  ];
}

/// Additional tafsirs that the user downloaded or imported. Since schema version 3.
@DataClassName('TafsirPackRow')
class TafsirPacks extends Table {
  TextColumn get sourceId => text()();
  TextColumn get nameAr => text()();

  /// Size of the texts, without what is stored only once.
  IntColumn get storedBytes => integer()();
  DateTimeColumn get installedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {sourceId};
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
