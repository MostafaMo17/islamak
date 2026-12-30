import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sakina/core/database/app_database.dart';
import 'package:sakina/core/database/seed/content_dataset.dart';
import 'package:sakina/core/database/seed/content_seeder.dart';
import 'package:sakina/core/utils/arabic_normalizer.dart';
import 'package:sakina/features/adhkar/data/drift_adhkar_repositories.dart';
import 'package:sakina/features/adhkar/domain/adhkar_models.dart';
import 'package:sakina/features/adhkar/domain/adhkar_repositories.dart';
import 'package:sakina/shared/widgets/library_filter_bar.dart';

final duasRepositoryProvider = Provider<DuasRepository>(
  (ref) => DriftDuasRepository(ref.watch(appDatabaseProvider).adhkarDao),
);

final duasProvider = StreamProvider.autoDispose<List<Dua>>((ref) async* {
  final repository = ref.watch(duasRepositoryProvider);
  await ref.watch(contentReadyProvider(ContentDataset.duas).future);
  await ref.watch(contentReadyProvider(ContentDataset.extraDuas).future);
  yield* repository.watchDuas();
});

/// Search ignores tashkeel and spelling variants, and looks at titles too.
List<Dua> filterDuas(List<Dua> duas, LibraryFilter filter) {
  final query = ArabicNormalizer.normalize(filter.query);
  return [
    for (final dua in duas)
      if ((filter.category == null || dua.category == filter.category) &&
          (!filter.favoritesOnly || dua.isFavorite) &&
          ArabicNormalizer.normalize('${dua.titleAr ?? ''} ${dua.textAr ?? ''}')
              .contains(query))
        dua,
  ];
}
