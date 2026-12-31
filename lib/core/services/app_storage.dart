import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

/// Where downloads live: `filesDir` on Android, which other apps cannot see and
/// which goes when the app is uninstalled.
final appStorageProvider = FutureProvider<Directory>(
  (ref) => getApplicationSupportDirectory(),
);
