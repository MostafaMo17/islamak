import 'package:drift/drift.dart';
import 'package:sakina/core/constants/app_enums.dart';
import 'package:sakina/core/database/stored_enum_converter.dart';

@DataClassName('FiqhEntryRow')
@TableIndex(name: 'fiqh_entries_category', columns: {#category})
class FiqhEntries extends Table {
  IntColumn get id => integer()();
  TextColumn get category => text()();
  TextColumn get title => text()();
  TextColumn get content => text()();
  BoolColumn get isFavorite => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('KhatmahPlanRow')
class KhatmahPlans extends Table {
  /// UUID, so that backups from two devices can be merged.
  TextColumn get id => text()();
  TextColumn get title => text()();
  DateTimeColumn get startDate => dateTime()();
  IntColumn get targetDays => integer()();
  IntColumn get startJuz => integer().withDefault(const Constant(1))();
  IntColumn get currentPage => integer().withDefault(const Constant(1))();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  DateTimeColumn get completedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('CityRow')
class Cities extends Table {
  IntColumn get id => integer()();
  TextColumn get nameAr => text()();

  /// Governorate or emirate, when people know the place by that name.
  TextColumn get regionAr => text().nullable()();

  /// Normalized name and region, for searching.
  TextColumn get nameNormalized => text()();
  TextColumn get countryCode => text().withLength(min: 2, max: 2)();
  TextColumn get countryNameAr => text()();
  RealColumn get latitude => real()();
  RealColumn get longitude => real()();

  /// IANA name such as `Africa/Cairo`: times are shown on the city's clock.
  TextColumn get timeZone => text()();
  TextColumn get defaultCalcMethod =>
      text().map(const StoredEnumConverter(CalcMethod.values))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Which bundled dataset versions have been imported, see `ContentSeeder`.
@DataClassName('ContentVersionRow')
class ContentVersions extends Table {
  TextColumn get dataset => text()();
  IntColumn get version => integer()();
  DateTimeColumn get importedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {dataset};
}
