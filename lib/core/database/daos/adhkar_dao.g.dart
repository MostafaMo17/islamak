// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'adhkar_dao.dart';

// ignore_for_file: type=lint
mixin _$AdhkarDaoMixin on DatabaseAccessor<AppDatabase> {
  $AdhkarCategoriesTable get adhkarCategories =>
      attachedDatabase.adhkarCategories;
  $AdhkarItemsTable get adhkarItems => attachedDatabase.adhkarItems;
  $AdhkarDailyProgressTable get adhkarDailyProgress =>
      attachedDatabase.adhkarDailyProgress;
  $TasbihSessionsTable get tasbihSessions => attachedDatabase.tasbihSessions;
  $DuasTable get duas => attachedDatabase.duas;
  AdhkarDaoManager get managers => AdhkarDaoManager(this);
}

class AdhkarDaoManager {
  final _$AdhkarDaoMixin _db;
  AdhkarDaoManager(this._db);
  $$AdhkarCategoriesTableTableManager get adhkarCategories =>
      $$AdhkarCategoriesTableTableManager(
        _db.attachedDatabase,
        _db.adhkarCategories,
      );
  $$AdhkarItemsTableTableManager get adhkarItems =>
      $$AdhkarItemsTableTableManager(_db.attachedDatabase, _db.adhkarItems);
  $$AdhkarDailyProgressTableTableManager get adhkarDailyProgress =>
      $$AdhkarDailyProgressTableTableManager(
        _db.attachedDatabase,
        _db.adhkarDailyProgress,
      );
  $$TasbihSessionsTableTableManager get tasbihSessions =>
      $$TasbihSessionsTableTableManager(
        _db.attachedDatabase,
        _db.tasbihSessions,
      );
  $$DuasTableTableManager get duas =>
      $$DuasTableTableManager(_db.attachedDatabase, _db.duas);
}
