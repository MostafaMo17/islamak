import 'package:sakina/core/database/daos/adhkar_dao.dart';
import 'package:sakina/core/utils/date_key.dart';
import 'package:sakina/features/adhkar/domain/adhkar_models.dart';
import 'package:sakina/features/adhkar/domain/adhkar_repositories.dart';

class DriftAdhkarRepository implements AdhkarRepository {
  const DriftAdhkarRepository(this._dao, this._now);

  final AdhkarDao _dao;
  final DateTime Function() _now;

  @override
  Future<List<AdhkarCategory>> categories() async => [
    for (final row in await _dao.categories())
      AdhkarCategory(id: row.id, slug: row.slug, titleAr: row.titleAr),
  ];

  @override
  Future<List<Dhikr>> itemsOf(int categoryId) async => [
    for (final row in await _dao.itemsOf(categoryId))
      Dhikr(
        id: row.id,
        textAr: row.textAr,
        repeatTarget: row.repeatTarget,
        reference: row.reference,
      ),
  ];

  @override
  Stream<Map<int, DhikrProgress>> watchProgress(DateTime day) => _dao
      .watchProgress(dateKeyOf(day))
      .map(
        (rows) => {
          for (final row in rows)
            row.itemId: DhikrProgress(
              count: row.currentCount,
              completed: row.completed,
            ),
        },
      );

  @override
  Future<DhikrProgress> countOnce(int dhikrId) async {
    final now = _now();
    final row = await _dao.countOnce(
      dateKey: dateKeyOf(now),
      itemId: dhikrId,
      now: now,
    );
    return DhikrProgress(count: row.currentCount, completed: row.completed);
  }
}

class DriftTasbihRepository implements TasbihRepository {
  const DriftTasbihRepository(this._dao, this._now);

  final AdhkarDao _dao;
  final DateTime Function() _now;

  @override
  Stream<List<TasbihSession>> watchSessions() => _dao.watchTasbihSessions().map(
    (rows) => [
      for (final row in rows)
        TasbihSession(
          id: row.id,
          label: row.label,
          target: row.target,
          count: row.currentCount,
          lifetimeCount: row.totalLifetimeCount,
        ),
    ],
  );

  @override
  Future<int> create({required String label, required int target}) =>
      _dao.createTasbihSession(label: label, target: target, now: _now());

  @override
  Future<void> increment(int id) => _dao.incrementTasbih(id, _now());

  @override
  Future<void> reset(int id) => _dao.resetTasbih(id, _now());
}

class DriftDuasRepository implements DuasRepository {
  const DriftDuasRepository(this._dao);

  final AdhkarDao _dao;

  @override
  Stream<List<Dua>> watchDuas() => _dao.watchDuas().map(
    (rows) => [
      for (final row in rows)
        Dua(
          id: row.id,
          category: row.category,
          textAr: row.textAr,
          isFavorite: row.isFavorite,
          reference: row.reference,
        ),
    ],
  );

  @override
  Future<void> setFavorite(int id, {required bool isFavorite}) =>
      _dao.setDuaFavorite(id, isFavorite: isFavorite);
}
