import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sakina/core/database/app_database.dart';
import 'package:sakina/core/database/seed/content_dataset.dart';
import 'package:sakina/core/database/seed/content_seeder.dart';
import 'package:sakina/core/utils/arabic_normalizer.dart';
import 'package:sakina/features/fiqh/data/drift_fiqh_repository.dart';
import 'package:sakina/features/fiqh/domain/fiqh_entry.dart';
import 'package:sakina/shared/widgets/library_filter_bar.dart';

final fiqhRepositoryProvider = Provider<FiqhRepository>(
  (ref) => DriftFiqhRepository(ref.watch(appDatabaseProvider).fiqhDao),
);

final fiqhEntriesProvider = StreamProvider.autoDispose<List<FiqhEntry>>((
  ref,
) async* {
  final repository = ref.watch(fiqhRepositoryProvider);
  await ref.watch(contentReadyProvider(ContentDataset.fiqh).future);
  yield* repository.watchEntries();
});

/// Search ignores tashkeel and spelling variants.
List<FiqhEntry> filterFiqh(List<FiqhEntry> entries, LibraryFilter filter) {
  final query = ArabicNormalizer.normalize(filter.query);
  return [
    for (final entry in entries)
      if ((filter.category == null || entry.category == filter.category) &&
          (!filter.favoritesOnly || entry.isFavorite) &&
          ArabicNormalizer.normalize('${entry.title} ${entry.content}')
              .contains(query))
        entry,
  ];
}
