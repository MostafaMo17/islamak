import 'package:drift/drift.dart';
import 'package:sakina/core/database/app_database.dart';
import 'package:sakina/core/database/tables/tracker_tables.dart';

part 'tracker_dao.g.dart';

@DriftAccessor(tables: [PrayerLogEntries])
class TrackerDao extends DatabaseAccessor<AppDatabase> with _$TrackerDaoMixin {
  TrackerDao(super.attachedDatabase);

  Stream<List<PrayerLogRow>> watchLogs() => (select(
    prayerLogEntries,
  )..orderBy([(t) => OrderingTerm(expression: t.dateKey)])).watch();

  /// Changes only the columns that [change] has.
  Future<void> saveLog(PrayerLogEntriesCompanion change) =>
      into(prayerLogEntries).insertOnConflictUpdate(change);
}
