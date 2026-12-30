import 'package:sakina/core/constants/quran_ref.dart';
import 'package:sakina/core/database/app_database.dart';
import 'package:sakina/core/database/daos/adhkar_dao.dart';
import 'package:sakina/core/utils/date_key.dart';
import 'package:sakina/features/adhkar/domain/adhkar_models.dart';
import 'package:sakina/features/adhkar/domain/adhkar_repositories.dart';

class DriftAdhkarRepository implements AdhkarRepository {
  const DriftAdhkarRepository(this._dao, this._now);

  final AdhkarDao _dao;
  final DateTime Function() _now;

  @override
  Future<List<AdhkarCategory>> library() async {
    final items = await _dao.allItems();
    return [
      for (final category in await _dao.categories())
        AdhkarCategory(
          id: category.id,
          slug: category.slug,
          titleAr: category.titleAr,
          items: [
            for (final row in items)
              if (row.categoryId == category.id)
                Dhikr(
                  id: row.id,
                  repeatTarget: row.repeatTarget,
                  titleAr: row.titleAr,
                  textAr: row.textAr,
                  quranRef: _refOf(
                    row.refSurahId,
                    row.refStartAyah,
                    row.refEndAyah,
                  ),
                  reference: row.reference,
                ),
          ],
        ),
    ];
  }

  @override
  Future<Map<int, int>> countsOn(DateTime day) async => {
    for (final row in await _dao.progressOn(dateKeyOf(day)))
      row.itemId: row.currentCount,
  };

  @override
  Future<void> saveCount(DateTime day, Dhikr dhikr, int count) =>
      _dao.saveProgress(
        AdhkarProgressRow(
          dateKey: dateKeyOf(day),
          itemId: dhikr.id,
          currentCount: count,
          completed: dhikr.isCompleteAt(count),
          updatedAt: _now(),
        ),
      );

  @override
  Future<void> clearCounts(DateTime day, Iterable<Dhikr> items) =>
      _dao.clearProgress(dateKeyOf(day), [for (final item in items) item.id]);
}

QuranRef? _refOf(int? surahId, int? startAyah, int? endAyah) =>
    surahId == null || startAyah == null || endAyah == null
    ? null
    : QuranRef(surahId: surahId, startAyah: startAyah, endAyah: endAyah);

class DriftTasbihRepository implements TasbihRepository {
  const DriftTasbihRepository(this._dao, this._now);

  static const List<String> _defaultPhrases = [
    'سبحان الله',
    'الحمد لله',
    'الله أكبر',
    'لا إله إلا الله',
    'أستغفر الله',
    'اللهم صل على محمد',
  ];
  static const int _defaultTarget = 33;

  final AdhkarDao _dao;
  final DateTime Function() _now;

  @override
  Future<TasbihState> load() => _dao.transaction(() async {
    var rows = await _dao.allTasbihSessions();
    if (rows.isEmpty) {
      for (final phrase in _defaultPhrases) {
        await _create(phrase);
      }
      rows = await _dao.allTasbihSessions();
    }
    if (!rows.any((row) => row.isActive)) {
      await _dao.activateTasbih(rows.first.id);
      rows = await _dao.allTasbihSessions();
    }
    return _toState(rows);
  });

  @override
  Future<TasbihState> addPhrase(String label) => _dao.transaction(() async {
    final rows = await _dao.allTasbihSessions();
    final existing = rows.where((row) => row.label == label).firstOrNull;
    await _dao.activateTasbih(existing?.id ?? await _create(label));
    return _toState(await _dao.allTasbihSessions());
  });

  @override
  Future<TasbihState> deletePhrase(int id) async {
    await _dao.deleteTasbih(id);
    return load();
  }

  @override
  Future<void> activate(int id) => _dao.activateTasbih(id);

  @override
  Future<void> setTarget(int id, int target) =>
      _dao.setTasbihTarget(id, target, _now());

  @override
  Future<void> increment(int id) => _dao.incrementTasbih(id, _now());

  @override
  Future<void> reset(int id) => _dao.resetTasbih(id, _now());

  Future<int> _create(String label) => _dao.createTasbihSession(
    label: label,
    target: _defaultTarget,
    now: _now(),
  );

  static TasbihState _toState(List<TasbihSessionRow> rows) => TasbihState(
    activeId: rows.firstWhere((row) => row.isActive).id,
    sessions: [
      for (final row in rows)
        TasbihSession(
          id: row.id,
          label: row.label,
          target: row.target,
          count: row.currentCount,
          lifetimeCount: row.totalLifetimeCount,
          isCustom: !_defaultPhrases.contains(row.label),
        ),
    ],
  );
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
          titleAr: row.titleAr,
          textAr: row.textAr,
          quranRef: _refOf(row.refSurahId, row.refStartAyah, row.refEndAyah),
          isFavorite: row.isFavorite,
          reference: row.reference,
        ),
    ],
  );

  @override
  Future<void> setFavorite(int id, {required bool isFavorite}) =>
      _dao.setDuaFavorite(id, isFavorite: isFavorite);
}
