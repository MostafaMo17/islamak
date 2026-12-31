import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sakina/core/constants/app_constants.dart';
import 'package:sakina/core/database/app_database.dart';
import 'package:sakina/core/database/seed/content_dataset.dart';
import 'package:sakina/core/database/seed/content_seeder.dart';
import 'package:sakina/core/error/app_failure.dart';
import 'package:sakina/core/error/result.dart';
import 'package:sakina/core/services/backup_service_contract.dart';
import 'package:sakina/core/storage/data_revision.dart';
import 'package:sakina/core/storage/preferences_service.dart';
import 'package:sakina/core/utils/clock.dart';

final backupServiceProvider = Provider<BackupServiceContract>(
  (ref) => JsonBackupService(
    database: ref.watch(appDatabaseProvider),
    preferences: ref.watch(loadedPreferencesProvider),
    seeder: ref.watch(contentSeederProvider),
    now: ref.watch(clockProvider),
    onRestored: ref.read(dataRevisionProvider.notifier).bump,
  ),
);

class JsonBackupService implements BackupServiceContract {
  const JsonBackupService({
    required this._database,
    required this._preferences,
    required this._seeder,
    required this._now,
    required this._onRestored,
  });

  /// Recognises the file. Unlike the app's name, this never changes.
  static const String _format = 'islamak-backup';

  final AppDatabase _database;
  final PreferencesService _preferences;
  final ContentSeeder _seeder;
  final DateTime Function() _now;
  final void Function() _onRestored;

  @override
  Future<String> exportJson() async {
    final db = _database;
    final favoriteDuas = db.select(db.duas)..where((t) => t.isFavorite);
    final favoriteFiqh = db.select(db.fiqhEntries)..where((t) => t.isFavorite);
    return db.transaction(
      () async => const JsonEncoder.withIndent(' ').convert({
        'format': _format,
        'app': AppConstants.appName,
        'schemaVersion': BackupServiceContract.schemaVersion,
        'createdAt': _now().toUtc().toIso8601String(),
        'preferences': _preferences.exportAll(),
        'bookmarks': await db.select(db.ayahBookmarks).get(),
        'adhkarProgress': await db.select(db.adhkarDailyProgress).get(),
        'tasbihSessions': await db.select(db.tasbihSessions).get(),
        'khatmahPlans': await db.select(db.khatmahPlans).get(),
        'prayerLog': await db.select(db.prayerLogEntries).get(),
        'favoriteDuas': [for (final row in await favoriteDuas.get()) row.id],
        'favoriteFiqh': [for (final row in await favoriteFiqh.get()) row.id],
      }),
    );
  }

  @override
  Result<BackupSummary> inspect(String json) {
    final Result<_Backup> parsed = _parse(json);
    return switch (parsed) {
      Err(:final failure) => Err(failure),
      Ok(value: final backup) => Ok(
        BackupSummary(
          createdAt: backup.createdAt,
          bookmarks: backup.bookmarks.length,
          adhkarDays: {for (final row in backup.adhkarProgress) row.dateKey}
              .length,
          tasbihPhrases: backup.tasbihSessions.length,
          favorites: backup.favoriteDuas.length + backup.favoriteFiqh.length,
          khatmahs: backup.khatmahPlans.length,
          trackedDays: backup.prayerLog?.length ?? 0,
        ),
      ),
    };
  }

  @override
  Future<Result<void>> restore(String json) async {
    final _Backup backup;
    switch (_parse(json)) {
      case Err(:final failure):
        return Err(failure);
      case Ok(:final value):
        backup = value;
    }

    try {
      // Favourites are marks on content rows, so the content has to be there.
      for (final dataset in [
        ContentDataset.duas,
        ContentDataset.extraDuas,
        ContentDataset.fiqh,
      ]) {
        await _seeder.seed(dataset);
      }
      await _database.transaction(() => _replaceRows(backup));
    } on Exception catch (error) {
      return Err(AppFailure(AppFailureKind.invalidData, '$error'));
    }
    await _preferences.replaceAll(backup.preferences);
    _onRestored();
    return const Ok(null);
  }

  Future<void> _replaceRows(_Backup backup) async {
    final db = _database;
    await db.delete(db.ayahBookmarks).go();
    await db.delete(db.adhkarDailyProgress).go();
    await db.delete(db.tasbihSessions).go();
    await db.delete(db.khatmahPlans).go();
    // An older backup knows nothing about it, so it says nothing against it.
    if (backup.prayerLog != null) await db.delete(db.prayerLogEntries).go();
    await db.batch((batch) {
      batch
        ..insertAll(db.ayahBookmarks, backup.bookmarks)
        ..insertAll(db.adhkarDailyProgress, backup.adhkarProgress)
        ..insertAll(db.tasbihSessions, backup.tasbihSessions)
        ..insertAll(db.khatmahPlans, backup.khatmahPlans)
        ..insertAll(db.prayerLogEntries, backup.prayerLog ?? const []);
    });
    await db
        .update(db.duas)
        .write(
          DuasCompanion.custom(
            isFavorite: db.duas.id.isIn(backup.favoriteDuas),
          ),
        );
    await db
        .update(db.fiqhEntries)
        .write(
          FiqhEntriesCompanion.custom(
            isFavorite: db.fiqhEntries.id.isIn(backup.favoriteFiqh),
          ),
        );
  }

  Result<_Backup> _parse(String source) {
    try {
      return Ok(_Backup.fromJson(jsonDecode(source) as Map<String, Object?>));
    } on FormatException catch (error) {
      return Err(AppFailure(AppFailureKind.invalidData, error.message));
    } on TypeError catch (error) {
      // A field is missing or has another type.
      return Err(AppFailure(AppFailureKind.invalidData, '$error'));
    }
  }
}

final class _Backup {
  _Backup.fromJson(Map<String, Object?> json)
    : createdAt = _header(json),
      preferences = PreferencesService.validate(
        json['preferences']! as Map<String, Object?>,
      ),
      bookmarks = _rows(json, 'bookmarks', AyahBookmarkRow.fromJson),
      adhkarProgress = _rows(
        json,
        'adhkarProgress',
        AdhkarProgressRow.fromJson,
      ),
      tasbihSessions = _rows(json, 'tasbihSessions', TasbihSessionRow.fromJson),
      khatmahPlans = _rows(json, 'khatmahPlans', KhatmahPlanRow.fromJson),
      prayerLog = json['schemaVersion'] == 1
          ? null
          : _rows(json, 'prayerLog', PrayerLogRow.fromJson),
      favoriteDuas = (json['favoriteDuas']! as List<Object?>)
          .cast<int>()
          .toList(),
      favoriteFiqh = (json['favoriteFiqh']! as List<Object?>)
          .cast<int>()
          .toList() {
    _check(
      adhkarProgress.every(
        (row) => _dateKey.hasMatch(row.dateKey) && row.currentCount >= 0,
      ),
      'adhkarProgress',
    );
    _check(
      prayerLog?.every((row) => _dateKey.hasMatch(row.dateKey)) ?? true,
      'prayerLog',
    );
    _check(
      tasbihSessions.every((row) => row.currentCount >= 0 && row.target >= 0) &&
          tasbihSessions.where((row) => row.isActive).length <= 1,
      'tasbihSessions',
    );
    _check(
      khatmahPlans.every(
            (row) =>
                row.targetDays > 0 &&
                row.startJuz >= 1 &&
                row.startJuz <= 30 &&
                row.currentPage >= 1 &&
                row.currentPage <= 605,
          ) &&
          khatmahPlans.where((row) => row.isActive).length <= 1,
      'khatmahPlans',
    );
  }

  static final RegExp _dateKey = RegExp(r'^\d{4}-\d{2}-\d{2}$');

  final DateTime createdAt;
  final Map<String, Object> preferences;
  final List<AyahBookmarkRow> bookmarks;
  final List<AdhkarProgressRow> adhkarProgress;
  final List<TasbihSessionRow> tasbihSessions;
  final List<KhatmahPlanRow> khatmahPlans;

  /// `null` in a backup from before there was one.
  final List<PrayerLogRow>? prayerLog;
  final List<int> favoriteDuas;
  final List<int> favoriteFiqh;

  static DateTime _header(Map<String, Object?> json) {
    _check(json['format'] == JsonBackupService._format, 'format');
    final version = json['schemaVersion'];
    _check(
      version is int &&
          version >= 1 &&
          version <= BackupServiceContract.schemaVersion,
      'schemaVersion',
    );
    return DateTime.parse(json['createdAt']! as String);
  }

  static List<T> _rows<T>(
    Map<String, Object?> json,
    String key,
    T Function(Map<String, dynamic>) fromJson,
  ) => [
    for (final row in json[key]! as List<Object?>)
      fromJson(row! as Map<String, dynamic>),
  ];

  static void _check(bool isValid, String field) {
    if (!isValid) throw FormatException('Invalid $field');
  }
}
