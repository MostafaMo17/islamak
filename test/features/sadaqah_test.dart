import 'dart:async';
import 'dart:convert';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/constants/app_constants.dart';
import 'package:sakina/core/theme/app_theme.dart';
import 'package:sakina/features/sadaqah/data/dedication_duas_data.dart';
import 'package:sakina/features/sadaqah/presentation/dedication_splash_screen.dart';
import 'package:sakina/features/sadaqah/presentation/widgets/dedication_portrait.dart';
import 'package:sakina/shared/widgets/calm_card.dart';

import '../helpers/fake_asset_bundle.dart';
import '../helpers/launch_app.dart';
import '../helpers/test_environment.dart';

final Uint8List _onePixelPng = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9'
  'awAAAABJRU5ErkJggg==',
);

void main() {
  group('DedicationPortrait', () {
    Future<void> pumpPortrait(
      WidgetTester tester, {
      PortraitFrameShape shape = PortraitFrameShape.arch,
    }) async {
      await tester.pumpWidget(
        DefaultAssetBundle(
          bundle: FakeAssetBundle(const {}),
          child: MaterialApp(
            theme: AppTheme.light,
            home: Center(child: DedicationPortrait(width: 180, shape: shape)),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('fills the frame from the top of the photo', (tester) async {
      await pumpPortrait(tester);
      final image = tester.widget<Image>(find.byType(Image));
      expect(image.alignment, Alignment.topCenter);
      expect(image.fit, BoxFit.cover);
      expect(image.filterQuality, FilterQuality.high);
      expect(
        image.image,
        const AssetImage('assets/images/dedication_photo.jpg'),
      );
    });

    testWidgets('never throws without a photo, in either shape', (
      tester,
    ) async {
      const sizes = {
        PortraitFrameShape.arch: Size(180, 225),
        PortraitFrameShape.circle: Size(180, 180),
      };
      for (final MapEntry(key: shape, value: size) in sizes.entries) {
        await pumpPortrait(tester, shape: shape);
        expect(tester.takeException(), isNull);
        expect(find.byType(DedicationPortraitPlaceholder), findsOneWidget);
        expect(tester.getSize(find.byType(DedicationPortrait)), size);
      }
    });
  });

  final splash = find.byType(DedicationSplashScreen);

  // A leftover timer or running animation fails any of these tests by itself.
  group('DedicationSplashScreen', () {
    testWidgets('shows the dedication right to left', (tester) async {
      await launchApp(tester);
      expect(find.text('صدقة جارية على روح المرحوم'), findsOneWidget);
      final name = find.text('عبدالله محمد عبدالله ابو العجوز غلاب');
      expect(name, findsOneWidget);
      expect(
        find.text(
          'اللهم اغفر له وارحمه، وأسكنه فسيح جناتك، '
          'واجعل هذا العمل في ميزان حسناته',
        ),
        findsOneWidget,
      );
      expect(Directionality.of(tester.element(name)), TextDirection.rtl);
      await skipDedication(tester);
    });

    testWidgets('draws a placeholder while the photo is missing', (
      tester,
    ) async {
      await launchApp(tester);
      await tester.pump();
      expect(find.byType(DedicationPortraitPlaceholder), findsOneWidget);
      expect(tester.takeException(), isNull);
      await skipDedication(tester);
    });

    testWidgets('shows the photo once it is bundled', (tester) async {
      final database = createTestDatabase();
      addTearDown(database.close);
      await tester.runAsync(() async {
        await launchApp(
          tester,
          database: database,
          assets: {AppConstants.dedicationPhotoAsset: _onePixelPng},
        );
        await Future<void>.delayed(const Duration(milliseconds: 100));
      });
      await tester.pump();
      final photo = tester.widget<RawImage>(
        find.descendant(
          of: find.byType(DedicationPortrait),
          matching: find.byType(RawImage),
        ),
      );
      expect(photo.image, isNotNull);
      expect(find.byType(DedicationPortraitPlaceholder), findsNothing);
      await skipDedication(tester);
    });

    testWidgets('a tap anywhere skips at once', (tester) async {
      await launchApp(tester);
      await tester.tapAt(const Offset(20, 60));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 260));
      await tester.pump();
      expect(splash, findsNothing);
      expect(screenTitle('اليوم'), findsOneWidget);
    });

    testWidgets('moves on by itself after the full duration', (tester) async {
      await launchApp(tester);
      await tester.pump(const Duration(milliseconds: 2700));
      expect(splash, findsOneWidget);
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();
      expect(splash, findsNothing);
      expect(screenTitle('اليوم'), findsOneWidget);
    });

    testWidgets('leads first-time users to onboarding', (tester) async {
      await launchApp(tester, onboarded: false);
      await tester.pumpAndSettle();
      expect(find.text('أين تصلّي؟'), findsOneWidget);
    });

    testWidgets('without animations it appears at once and stays as long', (
      tester,
    ) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await launchApp(tester);
      final fade = tester.widget<FadeTransition>(
        find.descendant(of: splash, matching: find.byType(FadeTransition)),
      );
      expect(fade.opacity.value, 1);
      await tester.pump(const Duration(milliseconds: 2700));
      expect(splash, findsOneWidget);
      await tester.pumpAndSettle();
      expect(splash, findsNothing);
    });

    testWidgets('fits a small phone with large text', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await launchApp(tester, size: const Size(320, 480));
      expect(tester.takeException(), isNull);
      await skipDedication(tester);
      expect(tester.takeException(), isNull);
    });
  });

  group('SadaqahScreen', () {
    late List<String> copied;
    late int lightHaptics;

    setUp(() {
      copied = [];
      lightHaptics = 0;
      TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
            if (call.method == 'Clipboard.setData') {
              copied.add(
                (call.arguments as Map<Object?, Object?>)['text']! as String,
              );
            }
            if (call.arguments == 'HapticFeedbackType.lightImpact') {
              lightHaptics++;
            }
            return null;
          });
    });

    tearDown(
      () => TestWidgetsFlutterBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null),
    );

    Future<void> open(WidgetTester tester) async {
      await launchApp(tester);
      await skipDedication(tester);
      await tester.tap(tabLabel('الزاد'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.text('على روح المرحوم عبدالله محمد عبدالله ابو العجوز غلاب'),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('copies the dedication', (tester) async {
      await open(tester);
      final button = find.text('نسخ نص الإهداء');
      expect(Directionality.of(tester.element(button)), TextDirection.rtl);

      await scrollAndTap(tester, button);
      await tester.pump();
      expect(find.text('تم النسخ'), findsOneWidget);
      expect(copied.single, contains(AppConstants.dedicationName));
      expect(copied.single, contains(AppConstants.dedicationPrayerLine));
      expect(lightHaptics, 1);
      await tester.pumpAndSettle();
    });

    testWidgets('leaving before the copy finishes is safe', (tester) async {
      await open(tester);
      final clipboard = Completer<void>();
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) => call.method == 'Clipboard.setData'
            ? clipboard.future
            : Future.value(),
      );
      await scrollAndTap(tester, find.text('نسخ نص الإهداء'));
      await tester.pumpWidget(const SizedBox());
      clipboard.complete();
      await tester.pump();
      expect(tester.takeException(), isNull);
    });

    testWidgets('shows all four duas and copies each one', (tester) async {
      await open(tester);
      expect(dedicationDuas, hasLength(4));
      for (final dua in dedicationDuas) {
        final card = find.ancestor(
          of: find.text(dua.text, skipOffstage: false),
          matching: find.byType(CalmCard, skipOffstage: false),
        );
        await scrollAndTap(
          tester,
          find.descendant(of: card, matching: find.byTooltip('نسخ الدعاء')),
        );
        await tester.pump();
        expect(copied.last, dua.text);
        expect(find.text('تم النسخ'), findsOneWidget);
        // Let the message leave before it can cover the next button.
        await tester.pumpAndSettle(const Duration(seconds: 1));
        await tester.pump(const Duration(seconds: 5));
        await tester.pumpAndSettle();
      }
      expect(copied, hasLength(4));
      expect(lightHaptics, 4);
    });
  });

  testWidgets('the home footer shows the whole name and opens the screen', (
    tester,
  ) async {
    await launchApp(tester, size: const Size(320, 780));
    await skipDedication(tester);
    final footer = find.text(AppConstants.dedicationFullLine);
    await tester.scrollUntilVisible(footer, 100);
    // One unclipped line that was scaled to fit the screen.
    expect(
      tester.renderObject<RenderParagraph>(footer).didExceedMaxLines,
      isFalse,
    );
    expect(tester.getRect(footer).left, greaterThanOrEqualTo(0));
    expect(tester.getRect(footer).right, lessThanOrEqualTo(320));

    await scrollAndTap(tester, footer);
    await tester.pumpAndSettle();
    expect(screenTitle('صدقة جارية'), findsOneWidget);
  });
}
