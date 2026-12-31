import 'package:drift/drift.dart' show Value;
import 'package:sakina/core/database/app_database.dart';
import 'package:sakina/core/database/daos/tracker_dao.dart';
import 'package:sakina/core/utils/date_key.dart';
import 'package:sakina/features/tracker/domain/worship_log.dart';

class DriftTrackerRepository implements TrackerRepository {
  const DriftTrackerRepository(this._dao, this._now);

  final TrackerDao _dao;
  final DateTime Function() _now;

  @override
  Stream<Map<DateTime, WorshipLog>> watchLogs() => _dao.watchLogs().map(
    (rows) => {
      for (final row in rows)
        DateTime.parse(row.dateKey): WorshipLog({
          if (row.fajr) WorshipMark.fajr,
          if (row.dhuhr) WorshipMark.dhuhr,
          if (row.asr) WorshipMark.asr,
          if (row.maghrib) WorshipMark.maghrib,
          if (row.isha) WorshipMark.isha,
          if (row.adhkarMorning) WorshipMark.adhkarMorning,
          if (row.adhkarEvening) WorshipMark.adhkarEvening,
          if (row.wirdDone) WorshipMark.wird,
        }),
    },
  );

  @override
  Future<void> setMark(DateTime day, WorshipMark mark, {required bool isDone}) {
    final row = PrayerLogEntriesCompanion.insert(
      dateKey: dateKeyOf(day),
      updatedAt: _now(),
    );
    final value = Value(isDone);
    return _dao.saveLog(switch (mark) {
      WorshipMark.fajr => row.copyWith(fajr: value),
      WorshipMark.dhuhr => row.copyWith(dhuhr: value),
      WorshipMark.asr => row.copyWith(asr: value),
      WorshipMark.maghrib => row.copyWith(maghrib: value),
      WorshipMark.isha => row.copyWith(isha: value),
      WorshipMark.adhkarMorning => row.copyWith(adhkarMorning: value),
      WorshipMark.adhkarEvening => row.copyWith(adhkarEvening: value),
      WorshipMark.wird => row.copyWith(wirdDone: value),
    });
  }
}
