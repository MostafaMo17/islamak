import 'package:drift/drift.dart';

/// What the user ticked off on one day. Since schema version 2.
@DataClassName('PrayerLogRow')
class PrayerLogEntries extends Table {
  /// Local date as `YYYY-MM-DD`, see `dateKeyOf`.
  TextColumn get dateKey => text().withLength(min: 10, max: 10)();
  BoolColumn get fajr => boolean().withDefault(const Constant(false))();
  BoolColumn get dhuhr => boolean().withDefault(const Constant(false))();
  BoolColumn get asr => boolean().withDefault(const Constant(false))();
  BoolColumn get maghrib => boolean().withDefault(const Constant(false))();
  BoolColumn get isha => boolean().withDefault(const Constant(false))();
  BoolColumn get adhkarMorning =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get adhkarEvening =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get wirdDone => boolean().withDefault(const Constant(false))();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {dateKey};
}
