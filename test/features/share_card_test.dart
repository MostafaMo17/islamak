import 'dart:math';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/constants/app_constants.dart';
import 'package:sakina/core/error/app_failure.dart';
import 'package:sakina/core/error/result.dart';
import 'package:sakina/core/services/share_service.dart';
import 'package:sakina/core/theme/share_card_theme.dart';
import 'package:sakina/features/share_card/application/card_export_service.dart';
import 'package:sakina/features/share_card/domain/share_card_content.dart';
import 'package:sakina/features/share_card/presentation/widgets/share_card.dart';
import 'package:sakina/shared/widgets/ornamental_divider.dart';

import '../helpers/launch_app.dart';

class _FakeExport implements CardExportService {
  Result<void> result = const Ok(null);
  int calls = 0;

  @override
  Future<Result<void>> export(RenderRepaintBoundary card) async {
    calls++;
    return result;
  }
}

class _RecordingShare extends Fake implements ShareService {
  Uint8List? png;

  @override
  Future<Result<void>> sharePng(
    Uint8List bytes, {
    required String fileName,
    String? text,
  }) async {
    png = bytes;
    return const Ok(null);
  }
}

void main() {
  testWidgets('previews, restyles and shares a dua', (tester) async {
    final export = _FakeExport();
    await launchApp(
      tester,
      overrides: [cardExportServiceProvider.overrideWithValue(export)],
    );
    await skipDedication(tester);
    await tester.tap(tabLabel('الزاد'));
    await tester.pumpAndSettle();
    await scrollAndTap(tester, find.text('الأدعية'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('مشاركة كبطاقة صورة').first);
    await tester.pumpAndSettle();

    ShareCard card() => tester.widget(find.byType(ShareCard));
    expect(card().theme, ShareCardTheme.lapis);
    Finder dedication() => find.descendant(
      of: find.byType(ShareCard),
      matching: find.text(AppConstants.dedicationFullLine),
    );
    expect(dedication(), findsOneWidget);

    await tester.tap(find.text('الورقي'));
    await tester.tap(find.text('إضافة سطر الصدقة الجارية'));
    await tester.pumpAndSettle();
    expect(card().theme, ShareCardTheme.paper);
    expect(dedication(), findsNothing);

    final share = find.text('مشاركة الصورة');
    await tester.ensureVisible(share);
    await tester.tap(share);
    await tester.pumpAndSettle();
    expect(export.calls, 1);

    export.result = const Err(AppFailure(AppFailureKind.unsupported));
    await tester.tap(share);
    await tester.pumpAndSettle();
    expect(find.textContaining('تعذّرت مشاركة الصورة'), findsOneWidget);
  });

  group('the image', () {
    double contrast(Color a, Color b) {
      final (la, lb) = (a.computeLuminance(), b.computeLuminance());
      return (max(la, lb) + 0.05) / (min(la, lb) + 0.05);
    }

    for (final theme in ShareCardTheme.values) {
      test('${theme.labelAr}: every text can be read', () {
        for (final color in [theme.text, theme.caption, theme.muted]) {
          expect(contrast(color, theme.background), greaterThan(4.5));
        }
      });
    }

    Future<void> show(
      WidgetTester tester,
      String text, {
      bool showDedication = true,
      String? caption = 'مصدر',
    }) => tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.rtl,
        child: SingleChildScrollView(
          child: Center(
            child: ShareCard(
              content: ShareCardContent(text: text, caption: caption),
              theme: ShareCardTheme.paper,
              showDedication: showDedication,
            ),
          ),
        ),
      ),
    );

    testWidgets('leaves room around the marks of short and long texts', (
      tester,
    ) async {
      for (final words in [2, 12, 60, 200]) {
        final text = List.filled(words, 'تَجْرِبَةٌ').join(' ');
        await show(tester, text);
        final card = tester.getRect(find.byType(ShareCard));
        final box = tester.getRect(find.text(text));
        final fontSize = tester.widget<Text>(find.text(text)).style!.fontSize!;
        // The frame is 16 from the edge.
        expect(
          box.top - card.top - 16,
          greaterThan(fontSize),
          reason: '$words',
        );
        expect(box.left - card.left, greaterThanOrEqualTo(40));
        expect(card.right - box.right, greaterThanOrEqualTo(40));
        expect(
          box.bottom,
          lessThan(tester.getRect(find.byType(OrnamentalDivider)).top),
        );
        expect(
          tester.getRect(find.text(AppConstants.dedicationFullLine)).bottom,
          lessThan(card.bottom - 32),
        );
      }
    });

    testWidgets('lines are balanced without adding one', (tester) async {
      final text = List.filled(9, 'كلمات').join(' ');
      await show(tester, text);
      final balanced = tester.renderObject<RenderBox>(find.text(text)).size;
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.rtl,
          child: Center(
            child: SizedBox(
              width: 280,
              child: Text(
                text,
                style: const TextStyle(fontSize: 26, height: 1.9),
              ),
            ),
          ),
        ),
      );
      final plain = tester.renderObject<RenderBox>(find.text(text)).size;
      expect(balanced.height, closeTo(plain.height, 1));
      expect(balanced.width, lessThanOrEqualTo(plain.width));
    });

    testWidgets('needs no ornament without a caption and dedication', (
      tester,
    ) async {
      await show(tester, 'نص', caption: null, showDedication: false);
      expect(find.byType(OrnamentalDivider), findsNothing);
      expect(find.text(AppConstants.dedicationFullLine), findsNothing);
    });
  });

  testWidgets('exports a PNG three times the card size', (tester) async {
    final share = _RecordingShare();
    final key = GlobalKey();
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.rtl,
        child: Center(
          child: RepaintBoundary(
            key: key,
            child: const SizedBox.square(dimension: ShareCard.width),
          ),
        ),
      ),
    );
    final card =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    await tester.runAsync(() => PngCardExportService(share).export(card));
    final header = ByteData.sublistView(share.png!);
    expect(share.png!.take(4), [0x89, 0x50, 0x4E, 0x47]);
    expect((header.getUint32(16), header.getUint32(20)), (1080, 1080));
  });
}
