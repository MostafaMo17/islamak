import 'package:drift/drift.dart';
import 'package:sakina/core/database/app_database.dart';
import 'package:sakina/core/database/tables/library_tables.dart';

part 'khatmah_dao.g.dart';

@DriftAccessor(tables: [KhatmahPlans])
class KhatmahDao extends DatabaseAccessor<AppDatabase> with _$KhatmahDaoMixin {
  KhatmahDao(super.attachedDatabase);

  Stream<KhatmahPlanRow?> watchActivePlan() =>
      (select(khatmahPlans)
            ..where((t) => t.isActive.equals(true))
            ..limit(1))
          .watchSingleOrNull();

  /// Finished and archived plans, newest first.
  Stream<List<KhatmahPlanRow>> watchPastPlans() =>
      (select(khatmahPlans)
            ..where((t) => t.isActive.equals(false))
            ..orderBy([
              (t) => OrderingTerm(
                expression: t.startDate,
                mode: OrderingMode.desc,
              ),
            ]))
          .watch();

  /// Starts [plan] and retires the previous one: one plan is active at a time.
  Future<void> startPlan(KhatmahPlansCompanion plan) {
    return transaction(() async {
      await (update(khatmahPlans)..where((t) => t.isActive.equals(true))).write(
        const KhatmahPlansCompanion(isActive: Value(false)),
      );
      await into(khatmahPlans).insert(plan);
    });
  }

  Future<void> setCurrentPage(String id, int page) =>
      (update(khatmahPlans)..where((t) => t.id.equals(id))).write(
        KhatmahPlansCompanion(currentPage: Value(page)),
      );

  Future<void> archivePlan(String id) =>
      (update(khatmahPlans)..where((t) => t.id.equals(id))).write(
        const KhatmahPlansCompanion(isActive: Value(false)),
      );

  Future<void> completePlan(String id, DateTime now) =>
      (update(khatmahPlans)..where((t) => t.id.equals(id))).write(
        KhatmahPlansCompanion(
          isActive: const Value(false),
          completedAt: Value(now),
        ),
      );
}
