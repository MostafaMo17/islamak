import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/constants/app_enums.dart';
import 'package:sakina/core/database/app_database.dart';
import 'package:sakina/core/storage/preference_keys.dart';
import 'package:sakina/core/storage/preferences_service.dart';
import 'package:sakina/core/utils/arabic_digits.dart';
import 'package:sakina/features/quran/presentation/reader/surah_reader.dart';
import 'package:sakina/shared/widgets/arabic_digits_formatter.dart';

import '../../helpers/launch_app.dart';
import '../../helpers/test_environment.dart';

void main() {
  test('digits of every keyboard are understood', () {
    expect(parseArabicInt('٦٠٤'), 604);
    expect(parseArabicInt('۶۰۴'), 604);
    expect(parseArabicInt(' 30 '), 30);
    for (final wrong in ['', 'صفحة', '٣أ', '-', '٣ ٠']) {
      expect(parseArabicInt(wrong), isNull, reason: wrong);
    }
  });

  test('the field takes digits only and shows them in Arabic', () {
    TextEditingValue type(String text) =>
        const ArabicDigitsFormatter().formatEditUpdate(
          TextEditingValue.empty,
          TextEditingValue(
            text: text,
            selection: TextSelection.collapsed(offset: text.length),
          ),
        );
    expect(type('604').text, '٦٠٤');
    expect(type('604').selection.baseOffset, 3);
    expect(type('6-0a4').text, '٦٠٤');
    expect(type('۱۲').text, '١٢');
  });

  group('in the Mushaf', () {
    late AppDatabase database;

    setUp(() async {
      database = createTestDatabase();
      // Each synthetic surah is on the page with its own number.
      await importSyntheticQuran(database, {1: 7, 22: 5, 114: 6});
    });
    tearDown(() => database.close());

    Future<PreferencesService> open(
      WidgetTester tester, {
      MushafReadingMode mode = MushafReadingMode.page,
    }) async {
      final store = await launchApp(
        tester,
        database: database,
        preferences: {PreferenceKeys.mushafReadingMode: mode.key},
      );
      await skipDedication(tester);
      await tester.tap(tabLabel('المصحف'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('الانتقال السريع'));
      await tester.pumpAndSettle();
      return store;
    }

    Future<void> type(WidgetTester tester, String number) async {
      await tester.enterText(find.byType(TextField), number);
      await tester.pumpAndSettle();
    }

    FilledButton button(WidgetTester tester) =>
        tester.widget(find.widgetWithText(FilledButton, 'انتقال'));

    testWidgets('a page number is checked before going there', (tester) async {
      final store = await open(tester);
      expect(button(tester).onPressed, isNull);
      for (final wrong in ['0', '605', '999']) {
        await type(tester, wrong);
        expect(find.text('اكتب رقمًا من ١ إلى ٦٠٤'), findsOneWidget);
        expect(button(tester).onPressed, isNull);
      }
      await tester.testTextInput.receiveAction(TextInputAction.go);
      await tester.pumpAndSettle();
      expect(find.text('الانتقال السريع'), findsOneWidget);

      await type(tester, '604');
      expect(find.textContaining('اكتب رقمًا'), findsNothing);
      await tester.tap(find.text('انتقال'));
      await tester.pumpAndSettle();
      expect(find.text('الانتقال السريع'), findsNothing);
      expect(store.mushafLastPage, 604);
    });

    testWidgets('a juz goes to its first page', (tester) async {
      final store = await open(tester);
      await tester.tap(find.text('الجزء'));
      await tester.pumpAndSettle();
      await type(tester, '31');
      expect(find.text('اكتب رقمًا من ١ إلى ٣٠'), findsOneWidget);
      await type(tester, '٣٠');
      expect(find.text('يبدأ من صفحة ٥٨٢'), findsOneWidget);
      await tester.testTextInput.receiveAction(TextInputAction.go);
      await tester.pumpAndSettle();
      expect(store.mushafLastPage, 582);
    });

    testWidgets('a surah shows its name first, also in surah mode', (
      tester,
    ) async {
      final store = await open(tester, mode: MushafReadingMode.surah);
      await tester.tap(find.text('السورة'));
      await tester.pumpAndSettle();
      await type(tester, '115');
      expect(find.text('اكتب رقمًا من ١ إلى ١١٤'), findsOneWidget);
      await type(tester, '114');
      expect(find.text('سورة تجربة ١١٤، صفحة ١١٤'), findsOneWidget);
      await tester.tap(find.text('انتقال'));
      await tester.pumpAndSettle();
      expect(store.mushafLastPage, 114);
      expect(tester.widget<SurahReader>(find.byType(SurahReader)).surahId, 114);
    });
  });
}
