import 'package:drift/drift.dart';
import 'package:sakina/core/database/app_database.dart';
import 'package:sakina/core/database/tables/library_tables.dart';

part 'fiqh_dao.g.dart';

@DriftAccessor(tables: [FiqhEntries])
class FiqhDao extends DatabaseAccessor<AppDatabase> with _$FiqhDaoMixin {
  FiqhDao(super.attachedDatabase);

  Stream<List<FiqhEntryRow>> watchEntries() => (select(
    fiqhEntries,
  )..orderBy([(t) => OrderingTerm(expression: t.id)])).watch();

  Future<void> setFavorite(int id, {required bool isFavorite}) =>
      (update(fiqhEntries)..where((t) => t.id.equals(id))).write(
        FiqhEntriesCompanion(isFavorite: Value(isFavorite)),
      );

  /// Rows without `isFavorite` keep the user's existing choice.
  Future<void> importEntries(List<FiqhEntriesCompanion> rows) =>
      batch((batch) => batch.insertAllOnConflictUpdate(fiqhEntries, rows));
}
