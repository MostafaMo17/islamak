import 'dart:convert';
import 'dart:io';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/constants/app_constants.dart';
import 'package:sakina/core/constants/app_enums.dart';
import 'package:sakina/core/constants/asset_paths.dart';
import 'package:sakina/core/constants/ayah_counts.dart';
import 'package:sakina/core/constants/mushaf_layout.dart';
import 'package:sakina/core/constants/quran_ref.dart';
import 'package:sakina/core/database/app_database.dart';
import 'package:sakina/core/database/seed/content_seeder.dart';
import 'package:sakina/core/router/app_routes.dart';
import 'package:sakina/core/storage/preference_keys.dart';
import 'package:sakina/core/theme/mushaf_theme.dart';
import 'package:sakina/features/quran/application/quran_providers.dart';
import 'package:sakina/features/quran/data/drift_quran_repository.dart';
import 'package:sakina/features/quran/data/quran_content_importer.dart';
import 'package:sakina/features/quran/domain/printed_page.dart';
import 'package:sakina/features/quran/presentation/reader/mushaf_page.dart';
import 'package:sakina/features/quran/presentation/reader/printed_text.dart';

import '../../helpers/fake_adhan_platform.dart';
import '../../helpers/fake_asset_bundle.dart';
import '../../helpers/launch_app.dart';
import '../../helpers/test_environment.dart';

/// The Quran, tafsir and fonts that ship with the app, through the real importer
/// and on the real screens.
void main() {
  late AppDatabase database;
  late QuranContentImporter importer;
  late DriftQuranRepository repository;
  final progress = <double>[];

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    ByteData read(String path) =>
        ByteData.sublistView(File(path).readAsBytesSync());
    await (FontLoader(
      'UthmanicHafs',
    )..addFont(Future.value(read('assets/fonts/UthmanicHafs.ttf')))).load();
    final plex = FontLoader('IBMPlexSansArabic');
    for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
      plex.addFont(
        Future.value(read('assets/fonts/IBMPlexSansArabic-$weight.ttf')),
      );
    }
    await plex.load();

    database = createTestDatabase();
    await seedBundledContent(database);
    repository = DriftQuranRepository(database.quranDao, DateTime.now);
    importer = QuranContentImporter(
      database,
      ContentSeeder(
        database,
        FakeAssetBundle({
          for (final path in [
            AssetPaths.quranJson,
            AssetPaths.tafsirMuyassarJson,
          ])
            path: File(path).readAsBytesSync(),
        }),
      ),
    );
    await importer.importBundled(onProgress: progress.add);
  });
  tearDownAll(() => database.close());

  test('the whole Quran is imported, once', () async {
    expect(progress.last, 1);
    expect(progress, [...progress]..sort());
    progress.clear();
    await importer.importBundled(onProgress: progress.add);
    expect(progress, isEmpty);

    final surahs = await repository.surahs();
    expect(surahs, hasLength(AppConstants.totalSurahs));
    expect(await database.quranDao.countAyahs(), AppConstants.totalAyahs);
    expect(
      surahs.fold(0, (sum, surah) => sum + surah.ayahCount),
      AppConstants.totalAyahs,
    );
    expect(surahs.first.nameAr, 'الفاتحة');
    expect(surahs.last.startPage, 604);
    expect(
      surahs.where((s) => s.revelationType == RevelationType.meccan),
      hasLength(86),
    );
  });

  test('every page has the lines of the printed Mushaf', () async {
    final basmala = (await repository.ayah(1001))!.textUthmani;
    var titles = 0;
    var basmalas = 0;
    var juz = 0;
    for (var page = 1; page <= AppConstants.totalMushafPages; page++) {
      final ayahs = await repository.ayahsOnPage(page);
      final lines = printedLinesOf(ayahs)!;
      expect(lines, hasLength(page <= 2 ? 8 : 15), reason: 'page $page');
      titles += lines.whereType<SurahTitleLine>().length;
      basmalas += lines.whereType<BasmalaLine>().length;
      if (ayahs.any((ayah) => ayah.juz == juz + 1)) {
        juz++;
        expect(MushafLayout.juzStartPage(juz), page, reason: 'juz $juz');
      }
      for (final ayah in ayahs) {
        expect(ayah.textUthmani, isNot(matches('[<>\n]')));
        expect(
          lines.whereType<BasmalaLine>().length,
          ayahs.where((a) => needsBasmala(a, basmala)).length,
        );
      }
    }
    // Not for al-Fatihah, where it is an ayah, and not for at-Tawbah.
    expect((titles, basmalas, juz), (114, 112, 30));
  });

  test('search ignores tashkeel, hamza and the joined vocative', () async {
    Future<List<int>> find(String query) async => [
      for (final hit in await repository.search(query)) hit.ayah.id,
    ];
    // 25:59 has all four words as well.
    expect(await find('الرحمن على العرش استوى'), [20005, 25059]);
    expect(await find('ٱلرَّحْمَٰنُ عَلَى الْعَرْشِ'), contains(20005));
    expect(await find('يا ايها الذين امنوا كتب عليكم الصيام'), [2183]);
    expect(await find('يا أيها الذين آمنوا كتب عليكم الصي'), [2183]);
    expect(await find('الله لا اله الا هو الحي القيوم لا تاخذه'), [2255]);
    expect(await find('هل اتاك حديث الغاشية'), [88001]);
    expect(await find('يا موسى إني أنا ربك'), isEmpty);
    expect(await find('يا موسى'), isNotEmpty);
  });

  test(
    'the ayah counts for checking downloads are those of the Quran',
    () async {
      final surahs = await database.quranDao.allSurahs();
      expect(ayahCounts, [for (final surah in surahs) surah.ayahCount]);
    },
  );

  test('every ayah has its tafsir, without markup', () async {
    final entries = await database.select(database.tafsirEntries).get();
    expect(entries, hasLength(AppConstants.totalAyahs));
    for (final entry in entries) {
      expect(entry.textContent.trim(), isNotEmpty);
      expect(entry.textContent, isNot(matches(r'[<>]|^\d|^\[')));
    }
  });

  test('every passage in the adhkar and duas exists', () async {
    final passages = <QuranRef>{};
    void collect(Object? json) {
      if (json is List<Object?>) json.forEach(collect);
      if (json is! Map<String, Object?>) return;
      if (json['quranRef'] case final Map<String, Object?> ref) {
        passages.add(
          QuranRef(
            surahId: ref['surahId']! as int,
            startAyah: ref['startAyah']! as int,
            endAyah: ref['endAyah']! as int,
          ),
        );
      }
      json.values.forEach(collect);
    }

    for (final path in [AssetPaths.adhkarJson, AssetPaths.duasJson]) {
      collect(jsonDecode(File(path).readAsStringSync()));
    }
    expect(passages.length, greaterThan(35));
    for (final passage in passages) {
      final ayahs = await repository.watchPassage(passage).first;
      expect(
        ayahs,
        hasLength(passage.endAyah - passage.startAyah + 1),
        reason: '${passage.surahId}:${passage.startAyah}',
      );
    }
  });

  test('everything declared in pubspec.yaml exists, and the version', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(
      pubspec,
      contains(
        'version: ${AppConstants.appVersion}+${AppConstants.appBuild}\n',
      ),
    );
    final paths = [
      for (final match in RegExp(
        r'^\s+- (?:asset: )?(assets/\S+)$',
        multiLine: true,
      ).allMatches(pubspec))
        match[1]!,
    ];
    expect(paths, hasLength(7));
    for (final path in paths) {
      expect(
        path.endsWith('/')
            ? Directory(path).existsSync()
            : File(path).existsSync(),
        isTrue,
        reason: path,
      );
      if (path.endsWith('.ttf')) {
        // Not an error page saved under the name of a font.
        expect(File(path).readAsBytesSync().take(4), [0, 1, 0, 0]);
      }
    }
    for (final path in [AssetPaths.quranJson, AssetPaths.tafsirMuyassarJson]) {
      expect(
        jsonDecode(File(path).readAsStringSync()),
        isA<Map<String, Object?>>(),
      );
    }
  });

  testWidgets('no printed line ever wraps or leaves the page', (tester) async {
    addTearDown(tester.view.reset);
    tester.view
      ..physicalSize = const Size(400, 900)
      ..devicePixelRatio = 1;
    // Every 9th page, plus the first ones and the shortest surahs.
    final pages = {1, 2, 3, 42, 187, 604, for (var p = 5; p < 604; p += 9) p};
    for (final size in const [Size(291, 470), Size(320, 560), Size(371, 700)]) {
      for (final page in pages) {
        final ayahs = (await tester.runAsync(
          () => repository.ayahsOnPage(page),
        ))!;
        await tester.pumpWidget(
          ProviderScope(
            overrides: [appDatabaseProvider.overrideWithValue(database)],
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: Center(
                child: SizedBox.fromSize(
                  size: size,
                  child: PrintedText(
                    lines: printedLinesOf(ayahs)!,
                    controller: ScrollController(),
                    colors: MushafThemeColors.paper,
                    highlightedAyahId: null,
                    onAyahTap: (_) {},
                    onAyahLongPress: (_) {},
                  ),
                ),
              ),
            ),
          ),
        );
        for (final line in tester.renderObjectList<RenderParagraph>(
          find.byType(RichText),
        )) {
          final style = line.text.style!;
          if (style.fontFamily != 'UthmanicHafs' || style.height != 1.6) {
            continue;
          }
          expect(
            line.size.height,
            lessThan(style.fontSize! * 1.6 * 1.3),
            reason: 'page $page at $size: ${line.text.toPlainText()}',
          );
        }
      }
    }
    await tester.pumpAndSettle();
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  group('screens', () {
    Future<void> launch(
      WidgetTester tester, {
      String mode = 'light',
      Size size = const Size(360, 800),
      Map<String, Object> preferences = const {},
    }) async {
      await launchApp(
        tester,
        size: size,
        database: database,
        adhan: FakeAdhanPlatform()
          ..permissions = FakeAdhanPlatform.permissionsWith(),
        clock: () => DateTime.utc(2027, 1, 1, 11, 20),
        preferences: {
          PreferenceKeys.cityId: 1,
          PreferenceKeys.themeMode: mode,
          PreferenceKeys.mushafLastPage: 293,
          ...preferences,
        },
      );
      await skipDedication(tester);
    }

    Future<void> go(WidgetTester tester, String route) async {
      tester.element(find.byType(Scaffold).first).go(route);
      await tester.pumpAndSettle();
    }

    for (final (mode, size) in [
      ('light', const Size(360, 800)),
      ('dark', const Size(320, 640)),
    ]) {
      testWidgets('every screen fits, $mode at $size', (tester) async {
        await launch(tester, mode: mode, size: size);
        for (final route in [
          AppRoutes.home,
          AppRoutes.quran,
          AppRoutes.quranPage(1),
          AppRoutes.quranPage(604),
          AppRoutes.prayerTimes,
          AppRoutes.qibla,
          AppRoutes.adhan,
          AppRoutes.zad,
          AppRoutes.sadaqah,
          AppRoutes.adhkar,
          AppRoutes.adhkarCategory('morning'),
          AppRoutes.tasbih,
          AppRoutes.recitation,
          AppRoutes.duas,
          AppRoutes.khatmah,
          AppRoutes.fiqh,
          AppRoutes.settings,
          AppRoutes.backup,
          AppRoutes.privacy,
          AppRoutes.batteryGuide,
        ]) {
          await go(tester, route);
          expect(tester.takeException(), isNull, reason: route);
          expect(
            Directionality.of(tester.element(find.byType(Scaffold).last)),
            TextDirection.rtl,
          );
        }
      });
    }

    testWidgets('home knows the surah, and the dhikr shows its ayah', (
      tester,
    ) async {
      await launch(tester);
      expect(find.text('سورة الإسراء، صفحة ٢٩٣'), findsOneWidget);
      await tester.tap(find.text('أكمل وردك'));
      await tester.pumpAndSettle();
      expect(find.byType(MushafPage), findsOneWidget);
      expect(find.byType(PrintedText), findsOneWidget);

      await go(tester, AppRoutes.adhkarCategory('morning'));
      expect(find.text('آية الكرسي (البقرة ٢٥٥)'), findsOneWidget);
      expect(find.textContaining('\u06DD٢٥٥'), findsOneWidget);
      expect(find.textContaining('يظهر النص هنا'), findsNothing);
    });

    testWidgets('a tap on a printed line opens the right ayah', (tester) async {
      await launch(tester, preferences: {PreferenceKeys.mushafLastPage: 604});
      await go(tester, AppRoutes.quran);
      // Line 12 of 15 begins the last surah.
      final text = tester.getRect(find.byType(PrintedText));
      await tester.tapAt(text.topRight + Offset(-30, text.height * 11.5 / 15));
      await tester.pumpAndSettle();
      expect(find.text('سورة الناس، الآية ١'), findsOneWidget);
      expect(find.text('التفسير الميسر'), findsOneWidget);
    });

    testWidgets('settings show the version and the sources', (tester) async {
      await launch(tester);
      await go(tester, AppRoutes.settings);
      await scrollAndTap(tester, find.text('المصادر والتراخيص'));
      await tester.pumpAndSettle();
      expect(find.textContaining('مجمع الملك فهد'), findsNWidgets(2));
      expect(find.text('tanzil.net'), findsOneWidget);
      await tester.tapAt(const Offset(180, 10));
      await tester.pumpAndSettle();
      expect(find.text('الإصدار ${AppConstants.appVersion}'), findsOneWidget);
    });
  });
}
