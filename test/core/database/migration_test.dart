import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sakina/core/database/app_database.dart';

import '../../helpers/test_environment.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  /// The database as version 1.1.0 left it, with something in every table that
  /// the user fills.
  AppDatabase openOldDatabase() => AppDatabase(
    NativeDatabase.memory(
      setup: (raw) => raw
        ..execute(readFixture('schema_v1.sql'))
        ..execute('''
INSERT INTO ayah_bookmarks VALUES
  ('b1', 2255, 2, 42, 'gold', 'ملاحظة', '2026-12-01T08:00:00.000Z');
INSERT INTO tasbih_sessions VALUES
  (7, 'ذكر مخصص', 99, 12, 1300, 1, '2026-12-01T08:00:00.000Z');
INSERT INTO adhkar_daily_progress VALUES
  ('2026-12-01', 101, 2, 1, '2026-12-01T08:00:00.000Z');
INSERT INTO khatmah_plans VALUES
  ('k1', 'ختمة', '2026-11-20T00:00:00.000', 30, 1, 233, 1, NULL);
INSERT INTO duas (id, category, text_ar, is_favorite) VALUES
  (1, 'prophetic', 'نص تجريبي', 1);
INSERT INTO tafsir_entries VALUES (5, 'muyassar', 1001, 'شرح', 'شرح');
INSERT INTO content_versions VALUES ('duas', 1, '2026-12-01T08:00:00.000Z');
PRAGMA user_version = 1;
'''),
    ),
  );

  /// Every column with its type, and every index. Not the SQL itself, because
  /// SQLite writes an added column in another place.
  Future<Set<String>> schemaOf(AppDatabase database) async => {
    for (final row
        in await database
            .customSelect(
              'SELECT m.type AS kind, m.name AS owner, c.name AS col, '
              'c.type AS type, c."notnull" AS required, c.dflt_value AS def, '
              'c.pk AS pk FROM sqlite_master m '
              'LEFT JOIN pragma_table_info(m.name) c',
            )
            .get())
      row.data.values.join('|'),
  };

  test('updating from 1.1.0 keeps everything the user made', () async {
    final database = openOldDatabase();
    addTearDown(database.close);

    final bookmark = (await database.quranDao.watchBookmarks().first).single;
    expect(bookmark.ayahId, 2255);
    expect(bookmark.note, 'ملاحظة');
    expect(bookmark.createdAt, DateTime.utc(2026, 12, 1, 8));

    final tasbih = (await database.adhkarDao.allTasbihSessions()).single;
    expect(tasbih.label, 'ذكر مخصص');
    expect(tasbih.currentCount, 12);
    expect(tasbih.totalLifetimeCount, 1300);
    expect(tasbih.isActive, isTrue);

    final progress = await database
        .select(database.adhkarDailyProgress)
        .getSingle();
    expect(progress.dateKey, '2026-12-01');
    expect(progress.currentCount, 2);
    expect(progress.completed, isTrue);

    final khatmah = await database.khatmahDao.watchActivePlan().first;
    expect(khatmah!.currentPage, 233);
    expect(khatmah.targetDays, 30);

    final dua = (await database.adhkarDao.watchDuas().first).single;
    expect(dua.isFavorite, isTrue);
    expect(await database.contentVersion('duas'), 1);

    final tafsir = await database.quranDao.tafsir(
      sourceId: 'muyassar',
      ayahId: 1001,
    );
    expect(tafsir!.row.textContent, 'شرح');
    expect(tafsir.lastAyahId, 1001);
  });

  test('the updated database can do what a new one can', () async {
    final updated = openOldDatabase();
    final fresh = createTestDatabase();
    addTearDown(updated.close);
    addTearDown(fresh.close);
    expect(await schemaOf(updated), await schemaOf(fresh));

    await updated.trackerDao.saveLog(
      PrayerLogEntriesCompanion.insert(
        dateKey: '2027-01-01',
        fajr: const Value(true),
        updatedAt: DateTime(2027),
      ),
    );
    expect((await updated.trackerDao.watchLogs().first).single.fajr, isTrue);

    await updated.quranDao.replaceTafsir(
      'other',
      [
        for (final (id, first) in [(1001, null), (1002, 1001)])
          TafsirEntriesCompanion.insert(
            sourceId: 'other',
            ayahId: id,
            textContent: first == null ? 'نص تجريبي' : '',
            textNormalized: '',
            sameAsAyahId: Value(first),
          ),
      ],
      pack: TafsirPacksCompanion.insert(
        sourceId: 'other',
        nameAr: 'تفسير تجريبي',
        storedBytes: 10,
        installedAt: DateTime(2027),
      ),
    );
    final found = await updated.quranDao.tafsir(
      sourceId: 'other',
      ayahId: 1002,
    );
    expect(found!.row.textContent, 'نص تجريبي');
  });
}
