import 'dart:typed_data';

import 'package:sakina/core/error/result.dart';

/// Hands content to the system share sheet, e.g. an ayah card as an image.
abstract interface class ShareServiceContract {
  Future<Result<void>> shareText(String text);
  Future<Result<void>> sharePng(Uint8List bytes, {required String fileName});
}
