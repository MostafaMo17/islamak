import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/constants/app_constants.dart';
import 'package:sakina/core/storage/preferences_service.dart';
import 'package:sakina/core/theme/app_colors.dart';

import 'helpers/launch_app.dart';

void main() {
  Future<PreferencesService> launch(
    WidgetTester tester, {
    bool onboarded = true,
  }) async {
    final preferences = await launchApp(tester, onboarded: onboarded);
    expect(find.text(AppConstants.dedicationName), findsOneWidget);
    await skipDedication(tester);
    return preferences;
  }

  Future<void> openTab(WidgetTester tester, String label) async {
    await tester.tap(tabLabel(label));
    await tester.pumpAndSettle();
  }

  testWidgets('launches in Arabic, right to left, with four tabs', (
    tester,
  ) async {
    await launch(tester);

    final context = tester.element(screenTitle('اليوم'));
    expect(Directionality.of(context), TextDirection.rtl);
    expect(Localizations.localeOf(context), const Locale('ar', 'EG'));

    const labels = ['اليوم', 'المصحف', 'المواقيت', 'الزاد'];
    final centers = [for (final l in labels) tester.getCenter(tabLabel(l)).dx];
    // The first tab is the rightmost one.
    expect(centers, [...centers]..sort((a, b) => b.compareTo(a)));
  });

  testWidgets('switches tabs and keeps each tab where it was', (tester) async {
    await launch(tester);
    for (final label in ['المصحف', 'المواقيت', 'الزاد', 'اليوم']) {
      await openTab(tester, label);
      expect(screenTitle(label), findsOneWidget);
    }

    await openTab(tester, 'المواقيت');
    await tester.tap(find.text('القبلة'));
    await tester.pumpAndSettle();
    expect(screenTitle('القبلة'), findsOneWidget);

    await openTab(tester, 'المصحف');
    await openTab(tester, 'المواقيت');
    expect(screenTitle('القبلة'), findsOneWidget);

    await openTab(tester, 'المواقيت');
    expect(screenTitle('المواقيت'), findsOneWidget);
  });

  testWidgets('opens every zad screen; tasbih hides the tabs', (tester) async {
    await launch(tester);
    await openTab(tester, 'الزاد');
    for (final name in [
      'صدقة جارية',
      'الأذكار',
      'المسبحة',
      'الأدعية',
      'خطة الختمة',
      'الفقه المبسط',
      'الإعدادات',
    ]) {
      await scrollAndTap(tester, find.text(name));
      await tester.pumpAndSettle();
      expect(screenTitle(name), findsOneWidget);
      expect(
        find.byType(NavigationBar).hitTestable(),
        name == 'المسبحة' ? findsNothing : findsOneWidget,
      );
      await tester.tap(find.byType(BackButton).hitTestable());
      await tester.pumpAndSettle();
    }
    expect(screenTitle('الزاد'), findsOneWidget);
  });

  testWidgets('the settings toggle switches and stores the theme', (
    tester,
  ) async {
    final preferences = await launch(tester);
    await openTab(tester, 'الزاد');
    await scrollAndTap(tester, find.text('الإعدادات'));
    await tester.pumpAndSettle();

    Color background() =>
        Theme.of(tester.element(screenTitle('الإعدادات')))
            .scaffoldBackgroundColor;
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
    expect(screenTitle('اليوم'), findsOneWidget);
    expect(preferences.onboardingCompleted, isTrue);

    await openTab(tester, 'الزاد');
    await scrollAndTap(tester, find.text('الإعدادات'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('إعادة عرض شاشة البداية'));
    await tester.pumpAndSettle();
    expect(find.text('أين تصلّي؟'), findsOneWidget);
  });
}
