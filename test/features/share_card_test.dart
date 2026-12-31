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
import 'package:sakina/features/share_card/presentation/widgets/share_card.dart';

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
