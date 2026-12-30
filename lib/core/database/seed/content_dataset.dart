import 'package:sakina/core/constants/asset_paths.dart';

/// Bundled content files. Raise [version] whenever a file's content changes,
/// and the next launch imports it again.
enum ContentDataset {
  /// Large, so the quran feature imports these two with progress.
  quran(AssetPaths.quranJson, version: 1),
  tafsirMuyassar(AssetPaths.tafsirMuyassarJson, version: 1),
  adhkar(AssetPaths.adhkarJson, version: 1),
  extraAdhkar(AssetPaths.extraAdhkarJson, version: 1),
  duas(AssetPaths.duasJson, version: 1),
  extraDuas(AssetPaths.extraDuasJson, version: 1),
  fiqh(AssetPaths.fiqhJson, version: 1),
  cities(AssetPaths.citiesJson, version: 1);

  const ContentDataset(this.assetPath, {required this.version});

  final String assetPath;
  final int version;
}
