import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// An asset bundle that holds exactly [files], whatever is on disk.
class FakeAssetBundle extends CachingAssetBundle {
  FakeAssetBundle(this.files);

  final Map<String, Uint8List> files;

  @override
  Future<ByteData> load(String key) async {
    if (key == 'AssetManifest.bin') {
      return const StandardMessageCodec().encodeMessage({
        for (final path in files.keys)
          path: [
            {'asset': path},
          ],
      })!;
    }
    final bytes = files[key];
    if (bytes == null) throw FlutterError('Asset not found: $key');
    return ByteData.sublistView(bytes);
  }
}
