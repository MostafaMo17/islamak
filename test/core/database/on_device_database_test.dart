import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sakina/core/constants/app_constants.dart';
import 'package:sakina/core/database/app_database.dart';

void main() {
  final messenger =
      TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
  const pathProvider = MethodChannel('plugins.flutter.io/path_provider');
  late Directory directory;

  setUp(() {
    directory = Directory.systemTemp.createTempSync('sakina_test');
    messenger.setMockMethodCallHandler(
      pathProvider,
      (_) async => directory.path,
    );
  });

  tearDown(() {
    messenger.setMockMethodCallHandler(pathProvider, null);
    directory.deleteSync(recursive: true);
  });

  /// Runs [body] with the provider the app uses: a file, opened on a
  /// background isolate.
  Future<T> withAppDatabase<T>(Future<T> Function(AppDatabase) body) async {
    final container = ProviderContainer();
    final database = container.read(appDatabaseProvider);
    try {
      return await body(database);
    } finally {
      await database.close();
      container.dispose();
    }
  }

  test('opens a file in WAL mode and keeps data after a restart', () async {
    final journalMode = await withAppDatabase((database) async {
      await database.adhkarDao.createTasbihSession(
        label: 'سبحان الله',
        target: 33,
        now: DateTime(2027),
      );
      final row = await database
          .customSelect('PRAGMA journal_mode')
          .getSingle();
      return row.read<String>('journal_mode');
    });
    expect(journalMode, 'wal');
    expect(
      File('${directory.path}/${AppConstants.databaseFileName}').existsSync(),
      isTrue,
    );

    final sessions = await withAppDatabase(
      (database) => database.adhkarDao.watchTasbihSessions().first,
    );
    expect(sessions.single.label, 'سبحان الله');
    expect(sessions.single.updatedAt, DateTime(2027));
  });
}
