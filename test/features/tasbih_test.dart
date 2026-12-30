import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/database/app_database.dart';
import 'package:sakina/core/services/haptics_service.dart';
import 'package:sakina/core/storage/preference_keys.dart';
import 'package:sakina/core/storage/preferences_service.dart';
import 'package:sakina/features/adhkar/application/tasbih_controller.dart';
import 'package:sakina/features/adhkar/domain/adhkar_models.dart';
import 'package:sakina/features/adhkar/presentation/widgets/tasbih_ring.dart';

import '../helpers/launch_app.dart';
import '../helpers/test_environment.dart';

void main() {
  late AppDatabase database;
  late RecordingHaptics haptics;

  setUp(() {
    database = createTestDatabase();
    haptics = RecordingHaptics();
  });
  tearDown(() => database.close());

  test('rounds follow the target while the count keeps growing', () {
    TasbihSession at(int count, {int target = 33}) => TasbihSession(
      id: 1,
      label: '',
      target: target,
      count: count,
      lifetimeCount: count,
    );
    expect(at(0).roundProgress, 0);
    expect(at(0).isRoundComplete, isFalse);
    expect(at(32).isRoundComplete, isFalse);
    expect(at(33).roundProgress, 1);
    expect(at(33).isRoundComplete, isTrue);
    expect(at(34).roundProgress, closeTo(1 / 33, 1e-9));
    expect(at(66).completedRounds, 2);
    expect(at(500, target: 0).roundProgress, 0);
    expect(at(500, target: 0).isRoundComplete, isFalse);
    expect(at(500, target: 0).completedRounds, 0);
  });

  group('TasbihController', () {
    /// A fresh container on the same database is an app restart.
    Future<T> session<T>(
      Future<T> Function(TasbihController controller, TasbihState state) body,
    ) async {
      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          hapticsServiceProvider.overrideWithValue(haptics),
          preferencesServiceProvider.overrideWithValue(
            await createTestPreferences(),
          ),
        ],
      );
      try {
        final state = await container.read(tasbihControllerProvider.future);
        return await body(
          container.read(tasbihControllerProvider.notifier),
          state,
        );
      } finally {
        container.dispose();
      }
    }

    Future<TasbihState> restart() => session((_, state) async => state);

    test('starts with the six phrases, once', () async {
      final first = await restart();
      expect(first.sessions.map((s) => s.label), [
        'سبحان الله',
        'الحمد لله',
        'الله أكبر',
        'لا إله إلا الله',
        'أستغفر الله',
        'اللهم صل على محمد',
      ]);
      expect(first.active.label, 'سبحان الله');
      expect((await restart()).sessions, hasLength(6));
    });

    test('count, target, phrase and total survive a restart', () async {
      await session((controller, state) async {
        await controller.select(state.sessions[1].id);
        await controller.setTarget(99);
        for (var i = 0; i < 5; i++) {
          await controller.increment();
        }
      });
      final state = await restart();
      expect(state.active.label, 'الحمد لله');
      expect(state.active.target, 99);
      expect(state.active.count, 5);
      expect(state.active.lifetimeCount, 5);
      expect(state.sessions.first.count, 0);
    });

    test('fast taps are all stored, and only the last one completes', () async {
      await session((controller, _) async {
        await Future.wait([
          for (var i = 0; i < 33; i++) controller.increment(),
        ]);
      });
      expect((await restart()).active.count, 33);
      expect(haptics.events, [
        for (var i = 0; i < 32; i++) 'selection',
        'success',
      ]);
    });

    test('reset keeps the lifetime total', () async {
      await session((controller, _) async {
        await controller.increment();
        await controller.increment();
        await controller.reset();
        await controller.increment();
      });
      final active = (await restart()).active;
      expect(active.count, 1);
      expect(active.lifetimeCount, 3);
    });

    test('a custom phrase is added once and stays selected', () async {
      await session((controller, _) async {
        await controller.addPhrase('  سبحان الله   وبحمده ');
        await controller.increment();
        await controller.addPhrase('الله أكبر');
        await controller.addPhrase('سبحان الله وبحمده');
        await controller.addPhrase('   ');
      });
      final state = await restart();
      expect(state.sessions, hasLength(7));
      expect(state.active.label, 'سبحان الله وبحمده');
      expect(state.active.count, 1);
    });

    test('only custom phrases can go, and another takes over', () async {
      final custom = await session((controller, _) async {
        await controller.addPhrase('ذكر مخصص');
        return (await controller.future).active;
      });
      expect(custom.isCustom, isTrue);
      await session((controller, state) async {
        expect(state.sessions.first.isCustom, isFalse);
        await controller.deletePhrase(custom.id);
      });
      final state = await restart();
      expect(state.sessions, hasLength(6));
      expect(state.active.label, 'سبحان الله');
    });
  });

  group('TasbihScreen', () {
    Future<PreferencesService> open(
      WidgetTester tester, {
      Size size = const Size(360, 780),
    }) async {
      final preferences = await launchApp(
        tester,
        database: database,
        haptics: haptics,
        size: size,
      );
      await skipDedication(tester);
      await tester.tap(tabLabel('الزاد'));
      await tester.pumpAndSettle();
      await scrollAndTap(tester, find.text('المسبحة'));
      await tester.pumpAndSettle();
      return preferences;
    }

    Finder count(String digits) => find.descendant(
      of: find.byType(TasbihRing),
      matching: find.text(digits),
    );

    testWidgets('counts a tap anywhere around the ring', (tester) async {
      await open(tester);
      expect(Directionality.of(tester.element(count('٠'))), TextDirection.rtl);
      haptics.events.clear();
      final ring = tester.getRect(find.byType(TasbihRing));
      await tester.tapAt(ring.center);
      await tester.tapAt(Offset(8, ring.top - 4));
      await tester.tapAt(Offset(352, ring.bottom + 4));
      await tester.pumpAndSettle();
      expect(count('٣'), findsOneWidget);
      expect(find.text('المجموع الكلي: ٣'), findsOneWidget);
      expect(haptics.events, ['selection', 'selection', 'selection']);
    });

    testWidgets('reset asks first, and cancelling keeps the count', (
      tester,
    ) async {
      await open(tester);
      final reset = find.byTooltip('تصفير العداد');
      await tester.tap(reset);
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);

      await tester.tap(find.byType(TasbihRing));
      await tester.pumpAndSettle();
      await tester.tap(reset);
      await tester.pumpAndSettle();
      await tester.tap(find.text('إلغاء'));
      await tester.pumpAndSettle();
      expect(count('١'), findsOneWidget);

      await tester.tap(reset);
      await tester.pumpAndSettle();
      await tester.tap(find.text('تصفير'));
      await tester.pumpAndSettle();
      expect(count('٠'), findsOneWidget);
      expect(find.text('المجموع الكلي: ١'), findsOneWidget);
    });

    testWidgets('switches target and phrase, and adds a phrase', (
      tester,
    ) async {
      await open(tester);
      expect(count('من ٣٣'), findsOneWidget);
      await tester.tap(find.text('٩٩'));
      await tester.pumpAndSettle();
      expect(count('من ٩٩'), findsOneWidget);
      await tester.tap(find.text('مفتوح'));
      await tester.pumpAndSettle();
      expect(count('عدّ مفتوح'), findsOneWidget);

      await tester.tap(find.text('سبحان الله'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('الله أكبر'));
      await tester.pumpAndSettle();
      expect(find.text('الله أكبر'), findsOneWidget);
      expect(count('من ٣٣'), findsOneWidget);

      await tester.tap(find.text('الله أكبر'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byType(TextField));
      await tester.enterText(find.byType(TextField), 'حسبي الله');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsNothing);
      expect(find.text('حسبي الله'), findsOneWidget);

      await tester.tap(find.text('حسبي الله'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('حذف سبحان الله'), findsNothing);
      final delete = find.byTooltip('حذف حسبي الله');
      await tester.ensureVisible(delete);
      await tester.pumpAndSettle();
      await tester.tap(delete);
      await tester.pumpAndSettle();
      await tester.tap(find.text('حذف'));
      await tester.pumpAndSettle();
      expect(find.text('حسبي الله'), findsNothing);
    });

    testWidgets('haptics can be turned off, and stay off', (tester) async {
      final preferences = await open(tester);
      await tester.tap(find.byTooltip('إيقاف الاهتزاز'));
      await tester.pumpAndSettle();
      haptics.events.clear();
      await tester.tap(find.byType(TasbihRing));
      await tester.pumpAndSettle();
      expect(haptics.events, isEmpty);
      expect(preferences.tasbihHaptics, isFalse);
      expect(find.byTooltip('تشغيل الاهتزاز'), findsOneWidget);
    });

    testWidgets('fits a small phone with large text', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await open(tester, size: const Size(320, 560));
      await tester.tap(find.byType(TasbihRing));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(count('١'), findsOneWidget);
    });
  });

  test('the haptics key is part of the allow-list', () {
    expect(PreferenceKeys.all, contains(PreferenceKeys.tasbihHaptics));
  });
}
