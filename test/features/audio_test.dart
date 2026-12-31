import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/constants/app_constants.dart';
import 'package:sakina/core/database/app_database.dart';
import 'package:sakina/core/error/app_failure.dart';
import 'package:sakina/core/services/native_channel.dart';
import 'package:sakina/features/audio/data/native_recitation_backend.dart';
import 'package:sakina/features/audio/domain/ayah_timing.dart';
import 'package:sakina/features/audio/domain/recitation_backend.dart';
import 'package:sakina/features/audio/domain/repeat_plan.dart';

import '../helpers/fake_downloads.dart';
import '../helpers/fake_recitation.dart';
import '../helpers/launch_app.dart';
import '../helpers/test_environment.dart';

/// Ayahs of one second each, after half a second of basmala.
String timingsJson(int count, {int extra = 0}) => jsonEncode({
  'data': {
    'ayahs': [
      [0, 0, 400],
      for (var ayah = 1; ayah <= count + extra; ayah++)
        [ayah, 500 + (ayah - 1) * 1000, 400 + ayah * 1000],
    ],
  },
});

void main() {
  test('timings are used only when every ayah has one', () {
    final timings = parseAyahTimings(timingsJson(4), ayahCount: 4);
    expect(timings, hasLength(4));
    expect((timings.first.start, timings.first.end), (500, 1400));
    // The closing words of the reciter are counted as one more.
    expect(
      parseAyahTimings(timingsJson(4, extra: 1), ayahCount: 4),
      hasLength(4),
    );
    expect(parseAyahTimings(timingsJson(3), ayahCount: 4), isEmpty);
    expect(parseAyahTimings('<html>', ayahCount: 4), isEmpty);
    expect(
      parseAyahTimings('{"data":{"ayahs":[[1,500,400]]}}', ayahCount: 1),
      isEmpty,
    );
  });

  group('RepeatPlan', () {
    final timings = parseAyahTimings(timingsJson(3), ayahCount: 3);

    test('goes through the surah once', () {
      final plan = RepeatPlan(timings, ayah: 2);
      expect(plan.marker, (position: 2400, target: null));
      expect(plan.finishAyah(), isTrue);
      expect(plan.ayah, 3);
      expect(plan.finishAyah(), isFalse);
      expect(plan.ayah, 3);
    });

    test('repeats each ayah as often as asked', () {
      final plan = RepeatPlan(timings, ayah: 1, ayahRepeat: 3);
      final heard = <int>[];
      do {
        heard.add(plan.ayah);
        final marker = plan.marker;
        // Jumps back except on the last round.
        expect(marker.target, plan.round == 3 ? null : plan.startOfAyah);
      } while (plan.finishAyah());
      expect(heard, [1, 1, 1, 2, 2, 2, 3, 3, 3]);
    });

    test('endless stays until the listener moves on', () {
      final plan = RepeatPlan(timings, ayah: 1, ayahRepeat: RepeatPlan.endless);
      for (var i = 0; i < 50; i++) {
        expect(plan.finishAyah(), isTrue);
      }
      expect(plan.ayah, 1);
      expect(plan.jumpTo(3), 2500);
      expect(plan.marker.target, 2500);
      plan.setAyahRepeat(1);
      expect(plan.finishAyah(), isFalse);
    });

    test('finds the ayah at a position', () {
      final plan = RepeatPlan(timings, ayah: 1);
      for (final (position, ayah) in [
        (0, 1),
        (1499, 1),
        (1500, 2),
        (9999, 3),
      ]) {
        plan.syncTo(position);
        expect(plan.ayah, ayah, reason: '$position');
      }
    });
  });

  test('every reciter in the catalog is complete', () {
    final reciters = readBundledReciters();
    expect(reciters.length, greaterThan(8));
    expect({for (final r in reciters) r.id}, hasLength(reciters.length));
    for (final reciter in reciters) {
      expect(reciter.id, matches(r'^[a-z0-9-]+$'));
      expect(reciter.sizesKb, hasLength(114));
      expect(reciter.audioOf(2).isScheme('https'), isTrue);
      expect(reciter.audioOf(2).path, endsWith('/002.mp3'));
      expect(reciter.timingsOf(112)!.path, contains('/surahs/112/'));
    }
  });

  test('Kotlin answers every command and its events are understood', () async {
    final messenger =
        TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
    const channel = MethodChannel(AppConstants.recitationChannel);
    final calls = <MethodCall>[];
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    final backend = NativeRecitationBackend(NativeChannel(channel: channel));
    addTearDown(backend.dispose);
    await backend.load(source: 'a', title: 'b', subtitle: 'c');
    await backend.play();
    await backend.pause();
    await backend.seek(5);
    await backend.setMarker((position: 9, target: null));
    await backend.setSubtitle('d');
    await backend.stop();
    expect(calls, hasLength(7));

    const root = 'android/app/src/main/kotlin/com/islamak/app/recitation';
    final kotlin = File('$root/RecitationChannel.kt').readAsStringSync();
    final service = File('$root/RecitationService.kt').readAsStringSync();
    expect(kotlin, contains('"${AppConstants.recitationChannel}"'));
    for (final call in calls) {
      expect(kotlin, contains('"${call.method}" ->'));
      for (final name
          in (call.arguments as Map<Object?, Object?>? ?? {}).keys) {
        expect(kotlin, contains('"$name"'));
      }
    }
    // Every event the service sends has a meaning in Dart.
    final sent = RegExp(r'emit\("(\w+)"').allMatches(service).map((m) => m[1]!);
    expect(sent.toSet(), hasLength(9));
    for (final event in sent) {
      expect(
        NativeRecitationBackend.eventFromMap({
          'event': event,
          'name': 'next',
          'value': true,
          'position': 1,
          'duration': 1,
        }),
        isNotNull,
        reason: event,
      );
    }
  });

  group('app', () {
    late AppDatabase database;
    late FakeRecitationBackend backend;
    late FakeDownloads downloads;
    late Directory storage;
    const api = 'https://api.mp3quran.net/v4/recitations/51/surahs';

    setUp(() async {
      database = createTestDatabase();
      await seedBundledContent(database);
      await importSyntheticQuran(database, {1: 3, 2: 4});
      backend = FakeRecitationBackend();
      downloads = FakeDownloads()
        ..texts['$api/1/ayah-timings'] = timingsJson(3)
        ..texts['$api/2/ayah-timings'] = timingsJson(4);
      storage = createTestStorage();
    });
    tearDown(() => database.close());

    Future<void> openRecitation(WidgetTester tester) async {
      await launchApp(
        tester,
        database: database,
        recitation: backend,
        downloads: downloads,
        storage: storage,
      );
      await skipDedication(tester);
      expect(find.byTooltip('إغلاق المشغّل'), findsNothing);
      await tester.tap(tabLabel('الزاد'));
      await tester.pumpAndSettle();
      await scrollAndTap(tester, find.text('التلاوة'));
      await tester.pumpAndSettle();
    }

    Future<void> start(WidgetTester tester, String surah) async {
      await tester.tap(find.text(surah));
      await tester.pumpAndSettle();
      backend
        ..report(const PlayerPrepared(5000))
        ..report(const PlayerPlaying(isPlaying: true));
      await tester.pumpAndSettle();
    }

    testWidgets('plays from the internet, follows and repeats ayahs', (
      tester,
    ) async {
      await openRecitation(tester);
      await start(tester, 'سورة تجربة 1');
      expect(backend.loads.single.source, startsWith('https://'));
      expect(backend.loads.single.source, endsWith('/001.mp3'));
      expect(find.text('سورة تجربة ١، الآية ١'), findsOneWidget);
      expect(backend.marker, (position: 1400, target: null));

      backend.reachMarker();
      await tester.pumpAndSettle();
      expect(find.text('سورة تجربة ١، الآية ٢'), findsOneWidget);
      expect(backend.subtitle, contains('الآية ٢'));

      await tester.tap(find.text('سورة تجربة ١، الآية ٢'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('٣ مرات'));
      await tester.pumpAndSettle();
      expect(backend.marker, (position: 2400, target: 1500));
      for (var i = 0; i < 2; i++) {
        backend.reachMarker();
      }
      await tester.pumpAndSettle();
      expect(find.text('الآية ٢ من ٣'), findsOneWidget);
      expect(backend.marker!.target, isNull);
      backend.reachMarker();
      await tester.pumpAndSettle();
      expect(find.text('الآية ٣ من ٣'), findsOneWidget);
    });

    testWidgets('the end of a surah stops, repeats or goes on', (tester) async {
      await openRecitation(tester);
      await start(tester, 'سورة تجربة 1');
      await tester.tap(find.textContaining('الآية ١'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('كرّر السورة'));
      await tester.pumpAndSettle();
      backend.report(const PlayerCompleted());
      await tester.pumpAndSettle();
      expect(backend.log.sublist(backend.log.length - 2), ['seek 0', 'play']);

      await tester.tap(find.text('السورة التالية'));
      await tester.pumpAndSettle();
      backend.report(const PlayerCompleted());
      await tester.pumpAndSettle();
      expect(backend.loads.last.title, contains('2'));

      backend.report(const PlayerPrepared(5000));
      await tester.tap(find.text('توقف'));
      await tester.pumpAndSettle();
      backend.report(const PlayerCompleted());
      await tester.pumpAndSettle();
      expect(backend.log.last, 'stop');
      expect(find.text('انتهت التلاوة.'), findsOneWidget);
    });

    testWidgets('lock screen buttons, failures and a late stop', (
      tester,
    ) async {
      await openRecitation(tester);
      await start(tester, 'سورة تجربة 2');
      backend.report(const PlayerNextPressed());
      await tester.pumpAndSettle();
      expect(backend.log.last, 'seek 1500');
      backend
        ..report(const PlayerPosition(1600))
        ..report(const PlayerPreviousPressed());
      await tester.pumpAndSettle();
      expect(backend.log.last, 'seek 500');

      backend
        ..report(const PlayerFailed('PLAYER 1'))
        ..report(const PlayerStopped());
      await tester.pumpAndSettle();
      expect(find.textContaining('تعذّر التشغيل'), findsOneWidget);
      await tester.tap(find.byTooltip('إعادة المحاولة'));
      await tester.pumpAndSettle();
      expect(backend.loads, hasLength(2));

      await tester.tap(find.byTooltip('إغلاق المشغّل'));
      await tester.tap(find.text('سورة تجربة 1'));
      await tester.pumpAndSettle();
      // Belongs to the surah before.
      backend.report(const PlayerStopped());
      await tester.pumpAndSettle();
      expect(find.byTooltip('إغلاق المشغّل'), findsOneWidget);
    });

    testWidgets('a downloaded surah plays from the phone and can go', (
      tester,
    ) async {
      await openRecitation(tester);
      await tester.tap(find.byTooltip('تحميل سورة تجربة 1'));
      await tester.pump();
      await tester.tap(find.byTooltip('تحميل سورة تجربة 2'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      downloads.report(25, 100);
      await tester.pumpAndSettle();
      expect(find.text('جارٍ التحميل ٢٥٪'), findsOneWidget);
      expect(find.text('في انتظار التحميل'), findsOneWidget);
      downloads.succeed();
      await tester.pumpAndSettle();
      expect(find.textContaining('محمّلة، '), findsOneWidget);
      expect(find.textContaining('المساحة المستخدمة'), findsOneWidget);
      downloads.fail(AppFailureKind.network);
      await tester.pumpAndSettle();
      expect(find.textContaining('لم يكتمل التحميل'), findsOneWidget);

      await tester.tap(find.text('سورة تجربة 1'));
      await tester.pumpAndSettle();
      expect(backend.loads.single.source, startsWith(storage.path));

      await tester.tap(find.text('حذف الكل'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'حذف الكل'));
      await tester.pumpAndSettle();
      expect(find.textContaining('لا توجد سور محمّلة'), findsOneWidget);
      expect(storage.listSync(recursive: true).whereType<File>(), isEmpty);
    });
  });
}
