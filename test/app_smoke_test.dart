import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/app.dart';
import 'package:sakina/core/storage/preference_keys.dart';
import 'package:sakina/core/storage/preferences_service.dart';
import 'package:sakina/core/theme/app_colors.dart';

import 'helpers/test_environment.dart';

void main() {
  Future<PreferencesService> launch(
    WidgetTester tester, {
    bool onboarded = true,
  }) async {
    tester.view
      ..physicalSize = const Size(1080, 2340)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final preferences = await createTestPreferences({
      PreferenceKeys.onboardingCompleted: onboarded,
      PreferenceKeys.themeMode: 'light',
    });
    await tester.pumpWidget(
      ProviderScope(
        overrides: [preferencesServiceProvider.overrideWithValue(preferences)],
        child: const App(),
      ),
    );
    await tester.pumpAndSettle();
    return preferences;
  }

  Finder tab(String label) => find.descendant(
    of: find.byType(NavigationBar),
    matching: find.text(label),
  );
  Finder title(String text) =>
      find.descendant(of: find.byType(AppBar), matching: find.text(text));

  Future<void> openTab(WidgetTester tester, String label) async {
    await tester.tap(tab(label));
    await tester.pumpAndSettle();
  }

  testWidgets('launches in Arabic, right to left, with four tabs', (
    tester,
  ) async {
    await launch(tester);

    final context = tester.element(title('اليوم'));
    expect(Directionality.of(context), TextDirection.rtl);
    expect(Localizations.localeOf(context), const Locale('ar', 'EG'));

    const labels = ['اليوم', 'المصحف', 'المواقيت', 'الزاد'];
    final centers = [for (final l in labels) tester.getCenter(tab(l)).dx];
    // The first tab is the rightmost one.
    expect(centers, [...centers]..sort((a, b) => b.compareTo(a)));
  });

  testWidgets('switches tabs and keeps each tab where it was', (tester) async {
    await launch(tester);
    for (final label in ['المصحف', 'المواقيت', 'الزاد', 'اليوم']) {
      await openTab(tester, label);
      expect(title(label), findsOneWidget);
    }

    await openTab(tester, 'المواقيت');
    await tester.tap(find.text('القبلة'));
    await tester.pumpAndSettle();
    expect(title('القبلة'), findsOneWidget);

    await openTab(tester, 'المصحف');
    await openTab(tester, 'المواقيت');
    expect(title('القبلة'), findsOneWidget);

    await openTab(tester, 'المواقيت');
    expect(title('المواقيت'), findsOneWidget);
  });

  testWidgets('opens every zad screen; tasbih hides the tabs', (tester) async {
    await launch(tester);
    await openTab(tester, 'الزاد');
    for (final name in [
      'الأذكار',
      'التسبيح',
      'الأدعية',
      'الختمة',
      'الفقه الميسّر',
      'الإعدادات',
    ]) {
      await tester.tap(find.text(name));
      await tester.pumpAndSettle();
      expect(title(name), findsOneWidget);
      expect(
        find.byType(NavigationBar).hitTestable(),
        name == 'التسبيح' ? findsNothing : findsOneWidget,
      );
      await tester.tap(find.byType(BackButton).hitTestable());
      await tester.pumpAndSettle();
    }
    expect(title('الزاد'), findsOneWidget);
  });

  testWidgets('the settings toggle switches and stores the theme', (
    tester,
  ) async {
    final preferences = await launch(tester);
    await openTab(tester, 'الزاد');
    await tester.tap(find.text('الإعدادات'));
    await tester.pumpAndSettle();

    Color background() =>
        Theme.of(tester.element(title('الإعدادات'))).scaffoldBackgroundColor;
    expect(background(), AppColors.lightBackground);

    await tester.tap(find.text('داكن'));
    await tester.pumpAndSettle();
    expect(background(), AppColors.darkBackground);
    expect(preferences.themeMode, ThemeMode.dark);
  });

  testWidgets('onboarding runs once and can be shown again', (tester) async {
    final preferences = await launch(tester, onboarded: false);
    expect(find.text('أين تصلّي؟'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);

    await tester.tap(find.text('التالي'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ابدأ'));
    await tester.pumpAndSettle();
    expect(title('اليوم'), findsOneWidget);
    expect(preferences.onboardingCompleted, isTrue);

    await openTab(tester, 'الزاد');
    await tester.tap(find.text('الإعدادات'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('إعادة عرض شاشة البداية'));
    await tester.pumpAndSettle();
    expect(find.text('أين تصلّي؟'), findsOneWidget);
  });
}
