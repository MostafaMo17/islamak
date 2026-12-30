// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'khatmah_dao.dart';

// ignore_for_file: type=lint
mixin _$KhatmahDaoMixin on DatabaseAccessor<AppDatabase> {
  $KhatmahPlansTable get khatmahPlans => attachedDatabase.khatmahPlans;
  KhatmahDaoManager get managers => KhatmahDaoManager(this);
}

class KhatmahDaoManager {
  final _$KhatmahDaoMixin _db;
  KhatmahDaoManager(this._db);
  $$KhatmahPlansTableTableManager get khatmahPlans =>
      $$KhatmahPlansTableTableManager(_db.attachedDatabase, _db.khatmahPlans);
}
