import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sakina/core/constants/app_constants.dart';
import 'package:sakina/core/constants/app_enums.dart';
import 'package:sakina/core/database/daos/adhkar_dao.dart';
import 'package:sakina/core/database/daos/cities_dao.dart';
import 'package:sakina/core/database/daos/fiqh_dao.dart';
import 'package:sakina/core/database/daos/khatmah_dao.dart';
import 'package:sakina/core/database/daos/quran_dao.dart';
import 'package:sakina/core/database/daos/tracker_dao.dart';
import 'package:sakina/core/database/stored_enum_converter.dart';
import 'package:sakina/core/database/tables/adhkar_tables.dart';
import 'package:sakina/core/database/tables/library_tables.dart';
import 'package:sakina/core/database/tables/quran_tables.dart';
import 'package:sakina/core/database/tables/tracker_tables.dart';

part 'app_database.g.dart';

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase(_openOnDevice());
  ref.onDispose(database.close);
  return database;
});

@DriftDatabase(
  tables: [
    Surahs,
    Ayahs,
    TafsirEntries,
    AyahBookmarks,
    AdhkarCategories,
    AdhkarItems,
    AdhkarDailyProgress,
    TasbihSessions,
    Duas,
    FiqhEntries,
    KhatmahPlans,
    Cities,
    ContentVersions,
    PrayerLogEntries,
    TafsirPacks,
  ],
  include: {'tables/ayahs_fts.drift'},
  daos: [QuranDao, AdhkarDao, FiqhDao, KhatmahDao, CitiesDao, TrackerDao],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) => migrator.createAll(),
    // Only ever adds. Every step stays forever: someone may update from any
    // version. `migration_test.dart` starts from the real schema of 1.1.0.
    onUpgrade: (migrator, from, to) async {
      if (from < 2) await migrator.createTable(prayerLogEntries);
      if (from < 3) {
        await migrator.createTable(tafsirPacks);
        await migrator.addColumn(tafsirEntries, tafsirEntries.sameAsAyahId);
      }
    },
    beforeOpen: (details) => customStatement('PRAGMA foreign_keys = ON'),
  );

  Future<int?> contentVersion(String dataset) async {
    final row = await (select(
      contentVersions,
    )..where((t) => t.dataset.equals(dataset))).getSingleOrNull();
    return row?.version;
  }

  Future<void> setContentVersion(String dataset, int version) =>
      into(contentVersions).insertOnConflictUpdate(
        ContentVersionsCompanion.insert(
          dataset: dataset,
          version: version,
          importedAt: DateTime.now(),
        ),
      );
}

/// Opens lazily, on a background isolate, so queries never block a frame.
QueryExecutor _openOnDevice() => LazyDatabase(() async {
  final directory = await getApplicationSupportDirectory();
  final file = File(p.join(directory.path, AppConstants.databaseFileName));
  return NativeDatabase.createInBackground(
    file,
    setup: (database) => database
      ..execute('PRAGMA journal_mode = WAL')
      // Android gives SQLite no usable temp directory for large sorts.
      ..execute('PRAGMA temp_store = MEMORY'),
  );
});
