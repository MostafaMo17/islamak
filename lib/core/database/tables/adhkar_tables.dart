import 'package:drift/drift.dart';

@DataClassName('AdhkarCategoryRow')
class AdhkarCategories extends Table {
  IntColumn get id => integer()();

  /// Stable name for code that targets one category: `morning`, `evening`.
  TextColumn get slug => text().unique()();
  TextColumn get titleAr => text()();
  IntColumn get sortOrder => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('AdhkarItemRow')
@TableIndex(name: 'adhkar_items_category', columns: {#categoryId, #sortOrder})
class AdhkarItems extends Table {
  IntColumn get id => integer()();
  IntColumn get categoryId => integer().references(AdhkarCategories, #id)();

  /// The occasion, or the name of the Quran passage.
  TextColumn get titleAr => text().nullable()();
  TextColumn get textAr => text().nullable()();

  /// A Quran passage instead of [textAr]: never store verse text here.
  IntColumn get refSurahId => integer().nullable()();
  IntColumn get refStartAyah => integer().nullable()();
  IntColumn get refEndAyah => integer().nullable()();
  TextColumn get reference => text().nullable()();
  IntColumn get repeatTarget => integer().withDefault(const Constant(1))();
  IntColumn get sortOrder => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('AdhkarProgressRow')
class AdhkarDailyProgress extends Table {
  /// Local date as `YYYY-MM-DD`, see `dateKeyOf`.
  TextColumn get dateKey => text().withLength(min: 10, max: 10)();

  /// An `AdhkarItems.id`. Not a foreign key: restoring a backup must work
  /// before the content has been imported.
  IntColumn get itemId => integer()();
  IntColumn get currentCount => integer().withDefault(const Constant(0))();
  BoolColumn get completed => boolean().withDefault(const Constant(false))();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {dateKey, itemId};
}

@DataClassName('TasbihSessionRow')
class TasbihSessions extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get label => text()();

  /// 33, 99, or 0 for an open count.
  IntColumn get target => integer().withDefault(const Constant(33))();
  IntColumn get currentCount => integer().withDefault(const Constant(0))();
  IntColumn get totalLifetimeCount =>
      integer().withDefault(const Constant(0))();

  /// The phrase shown when the tasbih opens. At most one row.
  BoolColumn get isActive => boolean().withDefault(const Constant(false))();
  DateTimeColumn get updatedAt => dateTime()();
}

@DataClassName('DuaRow')
@TableIndex(name: 'duas_category', columns: {#category})
class Duas extends Table {
  IntColumn get id => integer()();
  TextColumn get category => text()();
  TextColumn get titleAr => text().nullable()();
  TextColumn get textAr => text().nullable()();

  /// A Quran passage instead of [textAr]: never store verse text here.
  IntColumn get refSurahId => integer().nullable()();
  IntColumn get refStartAyah => integer().nullable()();
  IntColumn get refEndAyah => integer().nullable()();
  TextColumn get reference => text().nullable()();
  BoolColumn get isFavorite => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
