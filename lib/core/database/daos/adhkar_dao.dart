import 'dart:math';

import 'package:drift/drift.dart';
import 'package:sakina/core/database/app_database.dart';
import 'package:sakina/core/database/tables/adhkar_tables.dart';

part 'adhkar_dao.g.dart';

@DriftAccessor(
  tables: [
    AdhkarCategories,
    AdhkarItems,
    AdhkarDailyProgress,
    TasbihSessions,
    Duas,
  ],
)
class AdhkarDao extends DatabaseAccessor<AppDatabase> with _$AdhkarDaoMixin {
  AdhkarDao(super.attachedDatabase);

  // --- Adhkar ---

  Future<List<AdhkarCategoryRow>> categories() => (select(
    adhkarCategories,
  )..orderBy([(t) => OrderingTerm(expression: t.sortOrder)])).get();

  Future<List<AdhkarItemRow>> itemsOf(int categoryId) =>
      (select(adhkarItems)
            ..where((t) => t.categoryId.equals(categoryId))
            ..orderBy([(t) => OrderingTerm(expression: t.sortOrder)]))
          .get();

  Stream<List<AdhkarProgressRow>> watchProgress(String dateKey) => (select(
    adhkarDailyProgress,
  )..where((t) => t.dateKey.equals(dateKey))).watch();

  /// Counts one repetition, stopping at the item's target. Returns the new row.
  Future<AdhkarProgressRow> countOnce({
    required String dateKey,
    required int itemId,
    required DateTime now,
  }) {
    return transaction(() async {
      final item = await (select(
        adhkarItems,
      )..where((t) => t.id.equals(itemId))).getSingle();
      final previous =
          await (select(adhkarDailyProgress)..where(
                (t) => t.dateKey.equals(dateKey) & t.itemId.equals(itemId),
              ))
              .getSingleOrNull();

      final count = min((previous?.currentCount ?? 0) + 1, item.repeatTarget);
      final row = AdhkarProgressRow(
        dateKey: dateKey,
        itemId: itemId,
        currentCount: count,
        completed: count >= item.repeatTarget,
        updatedAt: now,
      );
      await into(adhkarDailyProgress).insertOnConflictUpdate(row);
      return row;
    });
  }

  Future<void> importAdhkar(
    List<AdhkarCategoriesCompanion> categoryRows,
    List<AdhkarItemsCompanion> itemRows,
  ) => batch((batch) {
    batch
      ..insertAllOnConflictUpdate(adhkarCategories, categoryRows)
      ..insertAllOnConflictUpdate(adhkarItems, itemRows);
  });

  // --- Tasbih ---

  Future<List<TasbihSessionRow>> allTasbihSessions() => (select(
    tasbihSessions,
  )..orderBy([(t) => OrderingTerm(expression: t.id)])).get();

  Future<int> createTasbihSession({
    required String label,
    required int target,
    required DateTime now,
  }) => into(tasbihSessions).insert(
    TasbihSessionsCompanion.insert(
      label: label,
      target: Value(target),
      updatedAt: now,
    ),
  );

  /// Makes [id] the active phrase and every other one inactive.
  Future<void> activateTasbih(int id) => update(tasbihSessions).write(
    TasbihSessionsCompanion.custom(isActive: tasbihSessions.id.equals(id)),
  );

  Future<void> deleteTasbih(int id) =>
      (delete(tasbihSessions)..where((t) => t.id.equals(id))).go();

  Future<void> setTasbihTarget(int id, int target, DateTime now) =>
      (update(tasbihSessions)..where((t) => t.id.equals(id))).write(
        TasbihSessionsCompanion(target: Value(target), updatedAt: Value(now)),
      );

  /// A single UPDATE, so fast taps cannot lose a count.
  Future<void> incrementTasbih(int id, DateTime now) =>
      (update(tasbihSessions)..where((t) => t.id.equals(id))).write(
        TasbihSessionsCompanion.custom(
          currentCount: tasbihSessions.currentCount + const Constant(1),
          totalLifetimeCount:
              tasbihSessions.totalLifetimeCount + const Constant(1),
          updatedAt: Variable(now),
        ),
      );

  /// Clears the current round and keeps the lifetime total.
  Future<void> resetTasbih(int id, DateTime now) =>
      (update(tasbihSessions)..where((t) => t.id.equals(id))).write(
        TasbihSessionsCompanion(
          currentCount: const Value(0),
          updatedAt: Value(now),
        ),
      );

  // --- Duas ---

  Stream<List<DuaRow>> watchDuas() =>
      (select(duas)..orderBy([(t) => OrderingTerm(expression: t.id)])).watch();

  Future<void> setDuaFavorite(int id, {required bool isFavorite}) =>
      (update(duas)..where((t) => t.id.equals(id))).write(
        DuasCompanion(isFavorite: Value(isFavorite)),
      );

  /// Rows without `isFavorite` keep the user's existing choice.
  Future<void> importDuas(List<DuasCompanion> rows) =>
      batch((batch) => batch.insertAllOnConflictUpdate(duas, rows));
}
