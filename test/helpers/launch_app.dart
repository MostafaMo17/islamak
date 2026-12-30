import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/app.dart';
import 'package:sakina/core/storage/preference_keys.dart';
import 'package:sakina/core/storage/preferences_service.dart';

import 'fake_asset_bundle.dart';
import 'test_environment.dart';

/// Starts the app on a phone-sized screen and stops on the dedication screen.
/// Without [assets] no photo is bundled, even if the project has one.
Future<PreferencesService> launchApp(
  WidgetTester tester, {
  bool onboarded = true,
  Map<String, Uint8List> assets = const {},
  Size size = const Size(360, 780),
}) async {
  tester.view
    ..physicalSize = size * 3
    ..devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  final preferences = await createTestPreferences({
    PreferenceKeys.onboardingCompleted: onboarded,
    PreferenceKeys.themeMode: 'light',
  });
  await tester.pumpWidget(
    DefaultAssetBundle(
      bundle: FakeAssetBundle(assets),
      child: ProviderScope(
        overrides: [preferencesServiceProvider.overrideWithValue(preferences)],
        child: const App(),
      ),
    ),
  );
  await tester.pump();
  return preferences;
}

/// Leaves the dedication screen the way a user would.
Future<void> skipDedication(WidgetTester tester) async {
  await tester.tap(find.text('اضغط للمتابعة'));
  await tester.pumpAndSettle();
}

Finder tabLabel(String label) =>
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label));

Finder screenTitle(String text) =>
    find.descendant(of: find.byType(AppBar), matching: find.text(text));

/// Scrolls the visible list until [target] can be tapped, then taps it.
Future<void> scrollAndTap(WidgetTester tester, Finder target) async {
  await tester.scrollUntilVisible(
    target,
    100,
    scrollable: find.descendant(
      of: find.byType(ListView).hitTestable(),
      matching: find.byType(Scrollable),
    ),
  );
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
}
