// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'fiqh_dao.dart';

// ignore_for_file: type=lint
mixin _$FiqhDaoMixin on DatabaseAccessor<AppDatabase> {
  $FiqhEntriesTable get fiqhEntries => attachedDatabase.fiqhEntries;
  FiqhDaoManager get managers => FiqhDaoManager(this);
}

class FiqhDaoManager {
  final _$FiqhDaoMixin _db;
  FiqhDaoManager(this._db);
  $$FiqhEntriesTableTableManager get fiqhEntries =>
      $$FiqhEntriesTableTableManager(_db.attachedDatabase, _db.fiqhEntries);
}
