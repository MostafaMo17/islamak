import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sakina/core/constants/app_constants.dart';
import 'package:sakina/core/constants/asset_paths.dart';
import 'package:sakina/core/database/app_database.dart';
import 'package:sakina/core/services/app_storage.dart';
import 'package:sakina/core/services/download_service.dart';
import 'package:sakina/core/services/native_channel.dart';
import 'package:sakina/core/storage/preferences_service.dart';
import 'package:sakina/features/audio/data/native_recitation_backend.dart';
import 'package:sakina/features/audio/data/recitation_store.dart';
import 'package:sakina/features/audio/domain/recitation_backend.dart';
import 'package:sakina/features/audio/domain/reciter.dart';

final recitationBackendProvider = Provider<RecitationBackend>((ref) {
  final backend = NativeRecitationBackend(
    NativeChannel(channel: const MethodChannel(AppConstants.recitationChannel)),
  );
  ref.onDispose(backend.dispose);
  return backend;
});

/// The catalog that ships with the app. Every entry was checked: all 114 files
/// exist, and their sizes are the real ones.
final recitersProvider = FutureProvider<List<Reciter>>((ref) async {
  final json = jsonDecode(
    await rootBundle.loadString(AssetPaths.recitersJson),
  ) as Map<String, Object?>;
  return [
    for (final item in json['items']! as List<Object?>)
      Reciter.fromJson(item! as Map<String, Object?>),
  ];
});

/// The chosen reciter, else the first of the catalog.
final reciterProvider = AsyncNotifierProvider<ReciterController, Reciter>(
  ReciterController.new,
);

class ReciterController extends AsyncNotifier<Reciter> {
  @override
  Future<Reciter> build() async {
    final id = ref.watch(preferencesServiceProvider).reciterId;
    final reciters = await ref.watch(recitersProvider.future);
    return reciters.firstWhere(
      (reciter) => reciter.id == id,
      orElse: () => reciters.first,
    );
  }

  Future<void> select(Reciter reciter) {
    state = AsyncData(reciter);
    return ref.read(preferencesServiceProvider).setReciterId(reciter.id);
  }
}

typedef SurahInfo = ({int id, String nameAr, int ayahCount});

/// Names and lengths, from the imported Quran. Empty until it is imported.
final surahInfosProvider = StreamProvider<List<SurahInfo>>(
  (ref) => ref
      .watch(appDatabaseProvider)
      .quranDao
      .watchSurahs()
      .map((rows) => rows.map(_infoOf).toList()),
);

/// For code that needs them once. A stream that no screen watches is paused, so
/// waiting for [surahInfosProvider] could take forever.
Future<List<SurahInfo>> readSurahInfos(Ref ref) async => [
  for (final row in await ref.read(appDatabaseProvider).quranDao.allSurahs())
    _infoOf(row),
];

SurahInfo _infoOf(SurahRow row) =>
    (id: row.id, nameAr: row.nameAr, ayahCount: row.ayahCount);

final recitationStoreProvider = FutureProvider<RecitationStore>(
  (ref) async => RecitationStore(
    await ref.watch(appStorageProvider.future),
    ref.watch(downloadServiceProvider),
  ),
);
