import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sakina/core/constants/app_constants.dart';
import 'package:sakina/core/error/app_failure.dart';
import 'package:sakina/core/error/result.dart';
import 'package:sakina/core/services/share_service.dart';

final cardExportServiceProvider = Provider<CardExportService>(
  (ref) => PngCardExportService(ref.watch(shareServiceProvider)),
);

abstract interface class CardExportService {
  /// Turns the painted [card] into an image and hands it on.
  Future<Result<void>> export(RenderRepaintBoundary card);
}

class PngCardExportService implements CardExportService {
  const PngCardExportService(this._share);

  static const double _pixelRatio = 3;

  final ShareService _share;

  @override
  Future<Result<void>> export(RenderRepaintBoundary card) async {
    final image = await card.toImage(pixelRatio: _pixelRatio);
    try {
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      if (data == null) {
        return const Err(AppFailure(AppFailureKind.platform, 'toByteData'));
      }
      return await _share.sharePng(
        data.buffer.asUint8List(),
        fileName: '${AppConstants.appNameLatin.toLowerCase()}-card.png',
      );
    } finally {
      image.dispose();
    }
  }
}
