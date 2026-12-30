import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/constants/app_constants.dart';
import 'package:sakina/core/constants/app_enums.dart';
import 'package:sakina/core/error/app_failure.dart';
import 'package:sakina/core/error/result.dart';
import 'package:sakina/core/services/share_service.dart';
import 'package:sakina/core/services/text_file_service.dart';
import 'package:sakina/core/storage/preference_keys.dart';
import 'package:sakina/core/storage/preferences_service.dart';
import 'package:sakina/features/sadaqah/sadaqah.dart';

import '../helpers/launch_app.dart';

class _FakeShare implements ShareService {
  final List<String> texts = [];

  @override
  Future<Result<void>> shareText(String text) async {
    texts.add(text);
    return const Ok(null);
  }

  final List<(String fileName, String content)> shared = [];

  @override
  Future<Result<void>> shareJson(
    String json, {
    required String fileName,
  }) async {
    shared.add((fileName, json));
    return const Ok(null);
  }

  @override
  Future<Result<void>> sharePng(
    Uint8List bytes, {
    required String fileName,
    String? text,
  }) async => const Err(AppFailure(AppFailureKind.unsupported));
}

class _FakeFiles implements TextFileService {
  Result<String?> next = const Ok(null);

  @override
  Future<Result<String?>> openJson() async => next;
}

void main() {
  group('onboarding', () {
    testWidgets('needs a city chosen by the user, then the muadhin', (
      tester,
    ) async {
      final preferences = await launchApp(tester, onboarded: false);
      await skipDedication(tester);
      expect(find.text('أين تصلّي؟'), findsOneWidget);
      expect(preferences.cityId, isNull);
      final next = find.widgetWithText(FilledButton, 'التالي');
      expect(tester.widget<FilledButton>(next).onPressed, isNull);

      await tester.tap(find.widgetWithText(ActionChip, 'قنا'));
      await tester.pumpAndSettle();
      expect(preferences.cityId, 27);
      await tester.tap(next);
      await tester.pumpAndSettle();

      final afasy = find.text('الشيخ مشاري راشد العفاسي');
      expect(Directionality.of(tester.element(afasy)), TextDirection.rtl);
      await tester.tap(afasy);
      await tester.ensureVisible(find.text('تنبيه قبل الأذان'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('تنبيه قبل الأذان'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('ابدأ'));
      await tester.pumpAndSettle();

      expect(preferences.muadhin, Muadhin.afasy);
      expect(preferences.preAdhanEnabled, isTrue);
      expect(preferences.onboardingCompleted, isTrue);
      expect(screenTitle('اليوم'), findsOneWidget);
      expect(find.text('قنا'), findsOneWidget);
    });

    testWidgets('can be skipped without choosing anything', (tester) async {
      final preferences = await launchApp(tester, onboarded: false);
      await skipDedication(tester);
      await tester.tap(find.text('تخطي'));
      await tester.pumpAndSettle();
      expect(screenTitle('اليوم'), findsOneWidget);
      expect(preferences.cityId, isNull);
      expect(preferences.onboardingCompleted, isTrue);
    });

    testWidgets('going back returns to the city', (tester) async {
      await launchApp(tester, onboarded: false);
      await skipDedication(tester);
      await tester.tap(find.widgetWithText(ActionChip, 'القاهرة'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('التالي'));
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('أين تصلّي؟'), findsOneWidget);
    });
  });

  group('settings', () {
    late _FakeShare share;
    late _FakeFiles files;

    setUp(() {
      share = _FakeShare();
      files = _FakeFiles();
    });

    Future<PreferencesService> open(
      WidgetTester tester, {
      String? screen,
    }) async {
      final preferences = await launchApp(
        tester,
        clock: () => DateTime(2027, 1, 2, 9),
        overrides: [
          shareServiceProvider.overrideWithValue(share),
          textFileServiceProvider.overrideWithValue(files),
        ],
      );
      await skipDedication(tester);
      await tester.tap(tabLabel('الزاد'));
      await tester.pumpAndSettle();
      await scrollAndTap(tester, find.text('الإعدادات'));
      await tester.pumpAndSettle();
      if (screen != null) {
        await scrollAndTap(tester, find.text(screen));
        await tester.pumpAndSettle();
      }
      return preferences;
    }

    testWidgets('are applied at once and stored', (tester) async {
      final preferences = await open(tester);
      await tester.tap(find.text('سيبيا'));
      await tester.pumpAndSettle();
      expect(preferences.mushafReadingTheme, MushafReadingTheme.sepia);

      final title = screenTitle('الإعدادات');
      final before = tester.getSize(title).height;
      await tester.drag(find.byType(Slider), const Offset(-150, 0));
      await tester.pumpAndSettle();
      expect(preferences.activeFontScale, greaterThan(1));
      expect(tester.getSize(title).height, greaterThan(before));
    });

    testWidgets('the dedication can be turned off for the next launch', (
      tester,
    ) async {
      final preferences = await open(tester);
      await scrollAndTap(tester, find.text('شاشة الصدقة الجارية عند الفتح'));
      await tester.pumpAndSettle();
      expect(preferences.showDedication, isFalse);

      await tester.pumpWidget(const SizedBox());
      await launchApp(
        tester,
        preferences: {PreferenceKeys.showDedication: false},
      );
      await tester.pumpAndSettle();
      expect(find.byType(DedicationSplashScreen), findsNothing);
      expect(screenTitle('اليوم'), findsOneWidget);
    });

    testWidgets('the privacy policy opens, and the app can be shared', (
      tester,
    ) async {
      await open(tester, screen: 'الخصوصية');
      expect(screenTitle('الخصوصية'), findsOneWidget);
      expect(find.textContaining('لا حسابات، ولا إعلانات'), findsOneWidget);
      await tester.tap(find.byType(BackButton).hitTestable());
      await tester.pumpAndSettle();

      await scrollAndTap(tester, find.text('شارك التطبيق كصدقة جارية'));
      await tester.pumpAndSettle();
      expect(share.texts.single, contains(AppConstants.dedicationName));
    });

    testWidgets('the battery guide explains each phone', (tester) async {
      await open(tester, screen: 'إرشادات البطارية');
      await scrollAndTap(tester, find.text('سامسونج'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.textContaining('وضع السكون'), findsOneWidget);
    });

    testWidgets('a backup goes out as a file and comes back', (tester) async {
      final preferences = await open(
        tester,
        screen: 'النسخ الاحتياطي والاستعادة',
      );
      await tester.tap(find.text('مشاركة كملف'));
      await tester.pumpAndSettle();
      final (name, json) = share.shared.single;
      expect(name, 'islamak-backup-2027-01-02.json');

      final changed = jsonDecode(json) as Map<String, dynamic>;
      (changed['preferences']
              as Map<String, dynamic>)[PreferenceKeys.themeMode] =
          'dark';
      files.next = Ok(jsonEncode(changed));
      await tester.tap(find.text('استعادة من ملف'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'استعادة'));
      await tester.pumpAndSettle();
      expect(find.text('تمت استعادة بياناتك.'), findsOneWidget);
      expect(preferences.themeMode, ThemeMode.dark);
      // Applied to the running app, not only stored.
      final context = tester.element(screenTitle('النسخ الاحتياطي'));
      expect(Theme.of(context).brightness, Brightness.dark);
    });

    testWidgets('pasted nonsense changes nothing', (tester) async {
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async =>
            call.method == 'Clipboard.getData' ? {'text': 'ليس نسخة'} : null,
      );
      await open(tester, screen: 'النسخ الاحتياطي والاستعادة');
      await tester.tap(find.text('استعادة من نص'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('لصق من الحافظة'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('معاينة'));
      await tester.pumpAndSettle();
      expect(find.textContaining('لم يتغير شيء'), findsOneWidget);
      expect(find.byType(AlertDialog), findsNothing);
    });
  });
}
