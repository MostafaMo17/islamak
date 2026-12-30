import 'package:flutter/services.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/constants/app_enums.dart';
import 'package:sakina/core/constants/quran_ref.dart';
import 'package:sakina/core/database/app_database.dart';
import 'package:sakina/core/error/result.dart';
import 'package:sakina/core/services/adhan_scheduler_service.dart';
import 'package:sakina/core/services/audio_service_contract.dart';
import 'package:sakina/core/storage/preference_keys.dart';
import 'package:sakina/core/storage/preferences_service.dart';
import 'package:sakina/features/quran/presentation/reader/ayah_paragraph.dart';
import 'package:sakina/features/quran/presentation/reader/mushaf_page.dart';
import 'package:sakina/features/quran/presentation/reader/surah_reader.dart';

import '../../helpers/launch_app.dart';
import '../../helpers/test_environment.dart';

class _FakePlatform extends Fake implements AdhanSchedulerService {
  final List<bool> screenLocks = [];

  @override
  Future<Result<void>> setKeepScreenOn(bool enabled) async {
    screenLocks.add(enabled);
    return const Ok(null);
  }
}

class _FakeAudio extends Fake
    implements AudioServiceContract, RecitationPlayer {
  final List<RecitationRequest> requests = [];

  @override
  String get defaultReciterId => 'test';

  @override
  RecitationPlayer get player => this;

  @override
  Future<Result<void>> play(RecitationRequest request) async {
    requests.add(request);
    return const Ok(null);
  }
}

void main() {
  late AppDatabase database;
  late _FakePlatform platform;

  setUp(() async {
    platform = _FakePlatform();
    database = createTestDatabase();
    await seedBundledContent(database);
  });
  tearDown(() => database.close());

  Future<PreferencesService> open(
    WidgetTester tester, {
    int page = 2,
    MushafReadingMode mode = MushafReadingMode.page,
    Size size = const Size(360, 780),
    List<Override> overrides = const [],
  }) async {
    final preferences = await launchApp(
      tester,
      database: database,
      size: size,
      preferences: {
        PreferenceKeys.mushafLastPage: page,
        PreferenceKeys.mushafReadingMode: mode.key,
      },
      overrides: [
        adhanSchedulerServiceProvider.overrideWithValue(platform),
        ...overrides,
      ],
    );
    await skipDedication(tester);
    await tester.tap(tabLabel('المصحف'));
    await tester.pumpAndSettle();
    return preferences;
  }

  Finder inText(String text) => find.textContaining(text, findRichText: true);
  Finder pageNumber(String digits) =>
      find.descendant(of: find.byType(MushafPage), matching: find.text(digits));

  /// Long-presses the first words of the first ayah on screen.
  Future<void> selectFirstAyah(WidgetTester tester) async {
    final paragraph = tester.getTopRight(find.byType(AyahParagraph).first);
    await tester.longPressAt(paragraph + const Offset(-20, 24));
    await tester.pumpAndSettle();
  }

  testWidgets('without data it explains which files to add', (tester) async {
    await open(tester);
    expect(find.text('المصحف جاهز لإضافة نصه الموثّق'), findsOneWidget);
    expect(find.text('assets/data/quran.json'), findsOneWidget);
    expect(find.byType(MushafPage), findsNothing);
  });

  testWidgets('a file can be imported from the clipboard', (tester) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async => call.method == 'Clipboard.getData'
          ? {'text': readFixture('sample_quran_fixture.json')}
          : null,
    );
    await open(tester);
    await tester.tap(find.text('استيراد ملف'));
    await tester.pumpAndSettle();
    // Parsing runs on a real isolate, outside the test's fake time.
    await tester.runAsync(() async {
      await tester.tap(find.text('لصق من الحافظة'));
      await Future<void>.delayed(const Duration(milliseconds: 800));
    });
    await tester.pumpAndSettle();
    expect(find.text('استوردت ٣٥ آية.'), findsOneWidget);
    await tester.tapAt(const Offset(180, 10));
    await tester.pumpAndSettle();
    expect(find.byType(MushafPage), findsOneWidget);
    expect(find.textContaining('لا يحتوي على المصحف كاملًا'), findsOneWidget);
  });

  group('page mode', () {
    setUp(() => importQuranFixture(database));

    testWidgets('opens at the last page, right to left', (tester) async {
      await open(tester);
      expect(pageNumber('٢'), findsOneWidget);
      expect(find.text('الجزء ١، الحزب ١'), findsOneWidget);
      expect(find.text('مدنية، ٣٠ آية'), findsOneWidget);
      expect(
        Directionality.of(tester.element(find.byType(MushafPage))),
        TextDirection.rtl,
      );
    });

    testWidgets('swiping to the right turns to the next page and saves it', (
      tester,
    ) async {
      final preferences = await open(tester);
      await tester.fling(find.byType(PageView), const Offset(300, 0), 1000);
      await tester.pumpAndSettle();
      expect(pageNumber('٣'), findsOneWidget);
      expect(preferences.mushafLastPage, 3);
    });

    testWidgets('a tap hides everything around the page, and back returns', (
      tester,
    ) async {
      await open(tester);
      await tester.tapAt(tester.getCenter(find.byType(MushafPage)));
      await tester.pumpAndSettle();
      expect(find.byType(AppBar).hitTestable(), findsNothing);
      expect(find.byType(NavigationBar), findsNothing);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(screenTitle('المصحف'), findsOneWidget);
    });

    testWidgets('an ayah opens tafsir, bookmark with tag, and copy', (
      tester,
    ) async {
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied = (call.arguments as Map)['text'] as String;
          }
          return null;
        },
      );
      await open(tester);
      await selectFirstAyah(tester);
      expect(find.text('سورة تجربة ثانية، الآية ١'), findsOneWidget);
      expect(find.text('شرح تجريبي 2:1'), findsOneWidget);

      await tester.tap(find.byTooltip('نسخ الآية والتفسير'));
      await tester.pumpAndSettle();
      expect(copied, contains('﴿١﴾'));
      expect(copied, contains('شرح تجريبي 2:1'));

      await tester.tap(find.text('علامة مرجعية'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('أخضر'));
      await tester.tap(find.text('أخضر'));
      await tester.pumpAndSettle();
      final row = (await database.quranDao.bookmarkOf(2001))!;
      expect((row.ayahId, row.colorTag), (2001, 'green'));

      final play = find.ancestor(
        of: find.byTooltip('التلاوة (قريبًا)'),
        matching: find.byType(IconButton),
      );
      expect(tester.widget<IconButton>(play.first).onPressed, isNull);
    });

    testWidgets('the play button works once there is an audio service', (
      tester,
    ) async {
      final audio = _FakeAudio();
      await open(
        tester,
        overrides: [audioServiceProvider.overrideWithValue(audio)],
      );
      await selectFirstAyah(tester);
      await tester.tap(find.byTooltip('تشغيل التلاوة'));
      await tester.pumpAndSettle();
      expect(
        audio.requests.single.passage,
        const QuranRef(surahId: 2, startAyah: 1, endAyah: 1),
      );
    });

    testWidgets('search jumps to the page and marks the ayah', (tester) async {
      final preferences = await open(tester);
      await tester.tap(find.byTooltip('الفهرس والبحث'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('بحث'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'السماء خامسه');
      await tester.pumpAndSettle();
      await tester.tap(find.text('تجربة ثانية، الآية ١٥، صفحة ٣'));
      await tester.pumpAndSettle();
      expect(pageNumber('٣'), findsOneWidget);
      expect(preferences.mushafLastPage, 3);
      final paragraph = tester.widget<AyahParagraph>(
        find.byType(AyahParagraph).first,
      );
      expect(paragraph.highlightedAyahId, 2015);
    });

    testWidgets('the index goes to a surah, a juz and a bookmark', (
      tester,
    ) async {
      final preferences = await open(tester);
      Future<void> openIndex(String tab) async {
        await tester.tap(find.byTooltip('الفهرس والبحث'));
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(Tab, tab));
        await tester.pumpAndSettle();
      }

      await openIndex('السور');
      await tester.tap(find.text('تجربة أخيرة'));
      await tester.pumpAndSettle();
      expect(preferences.mushafLastPage, 604);

      await openIndex('الأجزاء');
      await tester.tap(find.text('الجزء ٢'));
      await tester.pumpAndSettle();
      expect(preferences.mushafLastPage, 22);

      await openIndex('العلامات');
      expect(find.text('لا توجد علامات بعد'), findsOneWidget);
    });

    testWidgets('auto-scroll moves the page until a finger takes over', (
      tester,
    ) async {
      await open(tester, size: const Size(320, 480));
      double offset() => tester
          .state<ScrollableState>(
            find.descendant(
              of: find.byType(MushafPage),
              matching: find.byType(Scrollable),
            ),
          )
          .position
          .pixels;
      expect(offset(), 0);
      await tester.tap(find.byTooltip('تمرير تلقائي'));
      for (var i = 0; i < 60; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(offset(), inInclusiveRange(60, 80));

      await tester.drag(find.byType(MushafPage), const Offset(0, 30));
      await tester.pump();
      final stoppedAt = offset();
      await tester.pump(const Duration(seconds: 1));
      expect(offset(), closeTo(stoppedAt, 1));
      expect(find.byTooltip('تمرير تلقائي'), findsOneWidget);
    });

    testWidgets('keeps the screen on only while the reader is visible', (
      tester,
    ) async {
      await open(tester);
      expect(platform.screenLocks, [true]);
      await tester.tap(tabLabel('اليوم'));
      await tester.pumpAndSettle();
      expect(platform.screenLocks, [true, false]);
      await tester.tap(tabLabel('المصحف'));
      await tester.pumpAndSettle();
      expect(platform.screenLocks, [true, false, true]);
    });

    testWidgets('settings change the page colour, size and mode', (
      tester,
    ) async {
      final preferences = await open(tester);
      await tester.tap(find.byTooltip('إعدادات القراءة'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('ليلي'));
      await tester.tap(find.widgetWithText(SegmentedButton<int>, 'سريع'));
      await tester.pumpAndSettle();
      expect(preferences.mushafReadingTheme, MushafReadingTheme.night);
      await tester.tap(find.text('سورة'));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(180, 10));
      await tester.pumpAndSettle();
      expect(find.byType(SurahReader), findsOneWidget);
      expect(find.byType(MushafPage), findsNothing);
    });
  });

  group('surah mode', () {
    setUp(() => importQuranFixture(database));

    testWidgets('opens at the page and follows the scrolling', (tester) async {
      final preferences = await open(
        tester,
        page: 3,
        mode: MushafReadingMode.surah,
      );
      expect(inText('السَّمَاءِ'), findsWidgets);
      await tester.fling(
        find.byType(CustomScrollView),
        const Offset(0, -1500),
        3000,
      );
      await tester.pumpAndSettle();
      expect(preferences.mushafLastPage, 4);
    });

    testWidgets('continues with the next surah', (tester) async {
      await open(tester, page: 1, mode: MushafReadingMode.surah);
      expect(find.text('سورة تجربة أولى'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('التالية: تجربة ثانية'),
        200,
        scrollable: find.descendant(
          of: find.byType(SurahReader),
          matching: find.byType(Scrollable),
        ),
      );
      await tester.tap(find.text('التالية: تجربة ثانية'));
      await tester.pumpAndSettle();
      expect(find.text('سورة تجربة ثانية'), findsOneWidget);
    });
  });
}
