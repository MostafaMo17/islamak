import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:sakina/core/constants/app_enums.dart';
import 'package:sakina/core/database/app_database.dart';
import 'package:sakina/core/database/seed/content_seeder.dart';
import 'package:sakina/core/error/app_failure.dart';
import 'package:sakina/core/error/result.dart';
import 'package:sakina/core/services/json_backup_service.dart';
import 'package:sakina/core/storage/preferences_service.dart';

import '../../helpers/fake_asset_bundle.dart';
import '../../helpers/test_environment.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppDatabase database;
  late PreferencesService preferences;
  late int restores;

  JsonBackupService service() => JsonBackupService(
    database: database,
    preferences: preferences,
    seeder: ContentSeeder(database, FakeAssetBundle(const {})),
    now: () => DateTime.utc(2027, 1, 2, 3, 4),
    onRestored: () => restores++,
  );

  setUp(() async {
    restores = 0;
    database = createTestDatabase();
    await seedBundledContent(database);
    preferences = await createTestPreferences();
  });
  tearDown(() => database.close());

  /// Something in every part of a backup.
  Future<void> addUserData() async {
    final day = DateTime(2027, 1, 1, 8);
    await preferences.setCityId(27);
    await preferences.setMadhab(AsrMadhab.hanafi);
    await preferences.setMushafFontSize(30);
    await preferences.setAdhanEnabled(PrayerSlot.fajr, false);
    await database.quranDao.saveBookmark(
      AyahBookmarksCompanion.insert(
        id: 'b1',
        ayahId: 2255,
        surahId: 2,
        pageNumber: 42,
        colorTag: const Value('gold'),
        note: const Value('ملاحظة'),
        createdAt: day,
      ),
    );
    await database.adhkarDao.saveProgress(
      AdhkarProgressRow(
        dateKey: '2027-01-01',
        itemId: 101,
        currentCount: 1,
        completed: true,
        updatedAt: day,
      ),
    );
    final tasbih = await database.adhkarDao.createTasbihSession(
      label: 'ذكر مخصص',
      target: 99,
      now: day,
    );
    await database.adhkarDao.activateTasbih(tasbih);
    await database.adhkarDao.incrementTasbih(tasbih, day);
    await database.adhkarDao.setDuaFavorite(101, isFavorite: true);
    await database.fiqhDao.setFavorite(301, isFavorite: true);
    await database.khatmahDao.startPlan(
      KhatmahPlansCompanion.insert(
        id: 'k1',
        title: 'ختمة',
        startDate: day,
        targetDays: 30,
        currentPage: const Value(21),
      ),
    );
    await database.trackerDao.saveLog(
      PrayerLogEntriesCompanion.insert(
        dateKey: '2027-01-01',
        fajr: const Value(true),
        wirdDone: const Value(true),
        updatedAt: day,
      ),
    );
  }

  /// The user data, without the time the export was made.
  Future<Object?> snapshot() async {
    final json = jsonDecode(await service().exportJson()) as Map;
    return json..remove('createdAt');
  }

  AppFailureKind? failureOf(Result<Object?> result) => switch (result) {
    Err(:final failure) => failure.kind,
    Ok() => null,
  };

  test('restores everything onto an empty installation', () async {
    await addUserData();
    final before = await snapshot();
    final json = await service().exportJson();

    await database.close();
    database = createTestDatabase();
    await seedBundledContent(database);
    preferences = await createTestPreferences();
    expect(await snapshot(), isNot(before));

    expect((await service().restore(json)).isOk, isTrue);
    expect(await snapshot(), before);
    expect(restores, 1);
    expect(preferences.cityId, 27);
    expect(preferences.adhanEnabled(PrayerSlot.fajr), isFalse);
    final bookmark = (await database.quranDao.watchBookmarks().first).single;
    expect(bookmark.createdAt, DateTime(2027, 1, 1, 8));
  });

  test('replaces newer data instead of mixing with it', () async {
    final empty = await service().exportJson();
    await addUserData();
    expect((await service().restore(empty)).isOk, isTrue);
    expect(await database.quranDao.watchBookmarks().first, isEmpty);
    expect(await database.adhkarDao.allTasbihSessions(), isEmpty);
    expect(await database.khatmahDao.watchActivePlan().first, isNull);
    expect(preferences.cityId, isNull);
    final duas = await database.adhkarDao.watchDuas().first;
    expect(duas.where((dua) => dua.isFavorite), isEmpty);
  });

  test('reads a backup of 1.1.0, which had no worship log', () async {
    await addUserData();
    final old = jsonDecode(await service().exportJson()) as Map
      ..['schemaVersion'] = 1
      ..remove('prayerLog');
    await database.trackerDao.saveLog(
      PrayerLogEntriesCompanion.insert(
        dateKey: '2027-01-02',
        isha: const Value(true),
        updatedAt: DateTime(2027, 1, 2),
      ),
    );
    expect((await service().restore(jsonEncode(old))).isOk, isTrue);
    expect(await database.quranDao.watchBookmarks().first, hasLength(1));
    // It says nothing about the log, so the log stays.
    expect(await database.trackerDao.watchLogs().first, hasLength(2));
  });

  test('summarises a file without changing anything', () async {
    await addUserData();
    final summary = service()
        .inspect(await service().exportJson())
        .valueOrNull!;
    expect(summary.createdAt, DateTime.utc(2027, 1, 2, 3, 4));
    expect(summary.bookmarks, 1);
    expect(summary.adhkarDays, 1);
    expect(summary.tasbihPhrases, 1);
    expect(summary.favorites, 2);
    expect(summary.khatmahs, 1);
    expect(summary.trackedDays, 1);
    expect(restores, 0);
  });

  test('rejects every kind of damaged file and keeps the data', () async {
    await addUserData();
    final before = await snapshot();
    final good = await service().exportJson();
    String damaged(void Function(Map<String, dynamic> json) change) {
      final json = jsonDecode(good) as Map<String, dynamic>;
      change(json);
      return jsonEncode(json);
    }

    Map<String, dynamic> first(Map<String, dynamic> json, String key) =>
        (json[key] as List<dynamic>).first as Map<String, dynamic>;

    final files = {
      'empty': '',
      'not JSON': 'نص عادي',
      'cut off': good.substring(0, good.length ~/ 2),
      'a list': '[]',
      'another app': damaged((j) => j['format'] = 'other'),
      'a newer version': damaged((j) => j['schemaVersion'] = 3),
      'a missing part': damaged((j) => j.remove('bookmarks')),
      'a missing field': damaged((j) => first(j, 'bookmarks').remove('ayahId')),
      'a wrong type': damaged((j) => first(j, 'bookmarks')['ayahId'] = 'x'),
      'a wrong setting': damaged(
        (j) => (j['preferences'] as Map)['prayer.cityId'] = 'قنا',
      ),
      'a negative count': damaged(
        (j) => first(j, 'tasbihSessions')['currentCount'] = -1,
      ),
      'a bad date': damaged(
        (j) => first(j, 'adhkarProgress')['dateKey'] = '1/1/2027',
      ),
      'an impossible page': damaged(
        (j) => first(j, 'khatmahPlans')['currentPage'] = 9999,
      ),
    };
    for (final MapEntry(key: name, value: file) in files.entries) {
      expect(
        failureOf(service().inspect(file)),
        AppFailureKind.invalidData,
        reason: name,
      );
      expect((await service().restore(file)).isOk, isFalse, reason: name);
    }
    expect(await snapshot(), before);
    expect(restores, 0);
  });

  test('a failure halfway through the database rolls back', () async {
    await addUserData();
    final before = await snapshot();
    final json =
        jsonDecode(await service().exportJson()) as Map<String, dynamic>;
    // Passes validation, but breaks the primary key while inserting.
    final bookmarks = json['bookmarks'] as List<dynamic>;
    bookmarks.add(bookmarks.first);
    expect((await service().restore(jsonEncode(json))).isOk, isFalse);
    expect(await snapshot(), before);
  });
}
