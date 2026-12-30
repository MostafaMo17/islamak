// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cities_dao.dart';

// ignore_for_file: type=lint
mixin _$CitiesDaoMixin on DatabaseAccessor<AppDatabase> {
  $CitiesTable get cities => attachedDatabase.cities;
  CitiesDaoManager get managers => CitiesDaoManager(this);
}

class CitiesDaoManager {
  final _$CitiesDaoMixin _db;
  CitiesDaoManager(this._db);
  $$CitiesTableTableManager get cities =>
      $$CitiesTableTableManager(_db.attachedDatabase, _db.cities);
}
