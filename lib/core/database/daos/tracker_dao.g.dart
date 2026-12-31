// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tracker_dao.dart';

// ignore_for_file: type=lint
mixin _$TrackerDaoMixin on DatabaseAccessor<AppDatabase> {
  $PrayerLogEntriesTable get prayerLogEntries =>
      attachedDatabase.prayerLogEntries;
  TrackerDaoManager get managers => TrackerDaoManager(this);
}

class TrackerDaoManager {
  final _$TrackerDaoMixin _db;
  TrackerDaoManager(this._db);
  $$PrayerLogEntriesTableTableManager get prayerLogEntries =>
      $$PrayerLogEntriesTableTableManager(
        _db.attachedDatabase,
        _db.prayerLogEntries,
      );
}
