import 'package:drift/drift.dart' show Value;
import 'package:sakina/core/constants/mushaf_layout.dart';
import 'package:sakina/core/database/app_database.dart';
import 'package:sakina/core/database/daos/khatmah_dao.dart';
import 'package:sakina/features/khatmah/domain/khatmah_plan.dart';
import 'package:uuid/uuid.dart';

class DriftKhatmahRepository implements KhatmahRepository {
  const DriftKhatmahRepository(this._dao, this._now);

  final KhatmahDao _dao;
  final DateTime Function() _now;

  @override
  Stream<KhatmahPlan?> watchActivePlan() =>
      _dao.watchActivePlan().map((row) => row == null ? null : _toPlan(row));

  @override
  Stream<List<KhatmahPlan>> watchPastPlans() =>
      _dao.watchPastPlans().map((rows) => rows.map(_toPlan).toList());

  @override
  Future<void> start({
    required String title,
    required int targetDays,
    int startJuz = 1,
  }) => _dao.startPlan(
    KhatmahPlansCompanion.insert(
      id: const Uuid().v4(),
      title: title,
      startDate: _now(),
      targetDays: targetDays,
      startJuz: Value(startJuz),
      currentPage: Value(MushafLayout.juzStartPage(startJuz)),
    ),
  );

  @override
  Future<void> setCurrentPage(String planId, int page) =>
      _dao.setCurrentPage(planId, page);

  @override
  Future<void> archive(String planId) => _dao.archivePlan(planId);

  @override
  Future<void> complete(String planId) => _dao.completePlan(planId, _now());

  static KhatmahPlan _toPlan(KhatmahPlanRow row) => KhatmahPlan(
    id: row.id,
    title: row.title,
    startDate: row.startDate,
    targetDays: row.targetDays,
    startJuz: row.startJuz,
    currentPage: row.currentPage,
    completedAt: row.completedAt,
  );
}
