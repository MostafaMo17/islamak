import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sakina/core/database/app_database.dart';
import 'package:sakina/core/database/seed/content_json_mappers.dart';
import 'package:sakina/core/utils/clock.dart';
import 'package:sakina/features/adhkar/application/adhkar_providers.dart';
import 'package:sakina/features/adhkar/application/tasbih_controller.dart';
import 'package:sakina/features/khatmah/application/khatmah_controller.dart';

import '../helpers/sample_content.dart';
import '../helpers/test_environment.dart';

void main() {
  late AppDatabase database;
  late ProviderContainer container;
  late DateTime now;

  setUp(() {
    now = DateTime(2027, 1, 1, 23, 59);
    database = createTestDatabase();
    container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        clockProvider.overrideWithValue(() => now),
      ],
    );
  });

  tearDown(() async {
    container.dispose();
    await database.close();
  });

  test(
    'adhkar progress stops at the target and restarts the next day',
    () async {
      final adhkar = adhkarFromJson(sampleAdhkar);
      await database.adhkarDao.importAdhkar(adhkar.categories, adhkar.items);
      final repository = container.read(adhkarRepositoryProvider);

      expect((await repository.countOnce(1)).completed, isFalse);
      await repository.countOnce(1);
      expect((await repository.countOnce(1)).completed, isTrue);
      expect((await repository.countOnce(1)).count, 3);

      final firstDay = now;
      now = DateTime(2027, 1, 2, 0, 1);
      expect(await repository.watchProgress(now).first, isEmpty);
      expect((await repository.countOnce(1)).count, 1);
      expect((await repository.watchProgress(firstDay).first)[1]!.count, 3);
    },
  );

  test('tasbih counts are stored on every tap, even fast ones', () async {
    final controller = container.read(tasbihControllerProvider.notifier);
    final id = await controller.create(label: 'سبحان الله', target: 33);
    await Future.wait([for (var i = 0; i < 33; i++) controller.increment(id)]);

    final repository = container.read(tasbihRepositoryProvider);
    var session = (await repository.watchSessions().first).single;
    expect(session.count, 33);
    expect(session.isTargetReached, isTrue);

    await controller.reset(id);
    session = (await repository.watchSessions().first).single;
    expect(session.count, 0);
    expect(session.lifetimeCount, 33);
  });

  test('one khatmah is active at a time', () async {
    final repository = container.read(khatmahRepositoryProvider);
    await repository.start(title: 'الأولى', targetDays: 30);
    await repository.start(title: 'الثانية', targetDays: 60);

    final plan = (await repository.watchActivePlan().first)!;
    expect(plan.title, 'الثانية');
    await repository.setCurrentPage(plan.id, 42);
    expect((await repository.watchActivePlan().first)!.currentPage, 42);

    await repository.complete(plan.id);
    expect(await repository.watchActivePlan().first, isNull);
  });
}
