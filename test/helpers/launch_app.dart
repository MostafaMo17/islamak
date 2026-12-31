import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/app.dart';
import 'package:sakina/core/database/app_database.dart';
import 'package:sakina/core/database/seed/content_seeder.dart';
import 'package:sakina/core/services/adhan_scheduler_service.dart';
import 'package:sakina/core/services/app_storage.dart';
import 'package:sakina/core/services/download_service.dart';
import 'package:sakina/core/services/haptics_service.dart';
import 'package:sakina/core/storage/preference_keys.dart';
import 'package:sakina/core/storage/preferences_service.dart';
import 'package:sakina/core/utils/clock.dart';
import 'package:sakina/features/audio/application/audio_providers.dart';

import 'fake_adhan_platform.dart';
import 'fake_asset_bundle.dart';
import 'fake_downloads.dart';
import 'fake_recitation.dart';
import 'test_environment.dart';

/// Starts the app on a phone-sized screen and stops on the dedication screen.
/// Without [assets] no photo is bundled, even if the project has one.
Future<PreferencesService> launchApp(
  WidgetTester tester, {
  bool onboarded = true,
  Map<String, Uint8List> assets = const {},
  Map<String, Object> preferences = const {},
  Size size = const Size(360, 780),
  AppDatabase? database,
  DateTime Function()? clock,
  HapticsService? haptics,
  FakeAdhanPlatform? adhan,
  FakeDownloads? downloads,
  FakeRecitationBackend? recitation,
  Directory? storage,
  List<Override> overrides = const [],
}) async {
  tester.view
    ..physicalSize = size * 3
    ..devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  if (database == null) {
    final seeded = database = createTestDatabase();
    addTearDown(seeded.close);
    await tester.runAsync(() => seedBundledContent(seeded));
  }

  final store = await createTestPreferences({
    PreferenceKeys.onboardingCompleted: onboarded,
    PreferenceKeys.themeMode: 'light',
    ...preferences,
  });
  await tester.pumpWidget(
    DefaultAssetBundle(
      bundle: FakeAssetBundle(assets),
      child: ProviderScope(
        overrides: [
          loadedPreferencesProvider.overrideWithValue(store),
          appDatabaseProvider.overrideWithValue(database),
          // Whatever is in assets/data, tests only see what they imported.
          contentSeederProvider.overrideWithValue(
            ContentSeeder(database, FakeAssetBundle(const {})),
          ),
          if (clock != null) clockProvider.overrideWithValue(clock),
          if (haptics != null)
            hapticsServiceProvider.overrideWithValue(haptics),
          adhanSchedulerServiceProvider.overrideWithValue(
            adhan ?? FakeAdhanPlatform(),
          ),
          appStorageProvider.overrideWith(
            (ref) => storage ?? createTestStorage(),
          ),
          downloadServiceProvider.overrideWithValue(
            downloads ?? FakeDownloads(),
          ),
          recitersProvider.overrideWith((ref) => readBundledReciters()),
          recitationBackendProvider.overrideWithValue(
            recitation ?? FakeRecitationBackend(),
          ),
          ...overrides,
        ],
        child: const App(),
      ),
    ),
  );
  await tester.pump();
  return store;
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
    // The list itself comes first; search fields and chip rows scroll too.
    scrollable: find
        .descendant(
          of: find.byType(ListView).hitTestable(),
          matching: find.byType(Scrollable),
        )
        .first,
  );
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
}

/// Records which haptics the app asked for.
class RecordingHaptics implements HapticsService {
  final List<String> events = [];

  @override
  Future<void> selection() async => events.add('selection');

  @override
  Future<void> light() async => events.add('light');

  @override
  Future<void> success() async => events.add('success');
}

/// Does [work] in real time while the app keeps running in test time. Writing to
/// the database needs this when a screen is watching it, or each waits for the
/// other forever.
Future<void> runWhilePumping(
  WidgetTester tester,
  Future<void> Function() work,
) async {
  var isDone = false;
  await tester.runAsync(() async {
    unawaited(work().whenComplete(() => isDone = true));
  });
  for (var i = 0; i < 1000 && !isDone; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 5)),
    );
    await tester.pump();
  }
  expect(isDone, isTrue, reason: 'The work did not finish.');
}
