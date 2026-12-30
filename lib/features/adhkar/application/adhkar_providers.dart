import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sakina/core/database/app_database.dart';
import 'package:sakina/core/database/seed/content_dataset.dart';
import 'package:sakina/core/database/seed/content_seeder.dart';
import 'package:sakina/core/services/haptics_service.dart';
import 'package:sakina/core/storage/data_revision.dart';
import 'package:sakina/core/storage/preferences_service.dart';
import 'package:sakina/core/utils/clock.dart';
import 'package:sakina/features/adhkar/data/drift_adhkar_repositories.dart';
import 'package:sakina/features/adhkar/domain/adhkar_models.dart';
import 'package:sakina/features/adhkar/domain/adhkar_repositories.dart';

final adhkarRepositoryProvider = Provider<AdhkarRepository>(
  (ref) => DriftAdhkarRepository(
    ref.watch(appDatabaseProvider).adhkarDao,
    ref.watch(clockProvider),
  ),
);

final adhkarLibraryProvider = FutureProvider<List<AdhkarCategory>>((ref) async {
  final repository = ref.watch(adhkarRepositoryProvider);
  await ref.watch(contentReadyProvider(ContentDataset.adhkar).future);
  await ref.watch(contentReadyProvider(ContentDataset.extraAdhkar).future);
  return repository.library();
});

final adhkarAutoAdvanceProvider =
    NotifierProvider<AdhkarAutoAdvanceController, bool>(
      AdhkarAutoAdvanceController.new,
    );

class AdhkarAutoAdvanceController extends Notifier<bool> {
  @override
  bool build() => ref.watch(preferencesServiceProvider).adhkarAutoAdvance;

  Future<void> set(bool enabled) {
    state = enabled;
    return ref.read(preferencesServiceProvider).setAdhkarAutoAdvance(enabled);
  }
}

/// Today's counts by dhikr id. Rebuilt, and so emptied, when the day changes.
final adhkarCountsProvider =
    AsyncNotifierProvider<AdhkarCountsController, Map<int, int>>(
      AdhkarCountsController.new,
    );

/// Counts in memory first and saves each tap right after, like the tasbih.
class AdhkarCountsController extends AsyncNotifier<Map<int, int>> {
  @override
  Future<Map<int, int>> build() {
    ref.watch(dataRevisionProvider);
    return ref
        .watch(adhkarRepositoryProvider)
        .countsOn(ref.watch(todayProvider));
  }

  /// Counts one repetition, stopping at the target. Returns whether this one
  /// completed the dhikr.
  bool countOnce(Dhikr dhikr) {
    final counts = state.value;
    if (counts == null) return false;
    final count = (counts[dhikr.id] ?? 0) + 1;
    if (count > dhikr.repeatTarget) return false;

    state = AsyncData({...counts, dhikr.id: count});
    final isComplete = dhikr.isCompleteAt(count);
    final haptics = ref.read(hapticsServiceProvider);
    unawaited(isComplete ? haptics.success() : haptics.selection());
    unawaited(
      ref
          .read(adhkarRepositoryProvider)
          .saveCount(ref.read(todayProvider), dhikr, count),
    );
    return isComplete;
  }

  Future<void> reset(AdhkarCategory category) async {
    final counts = state.value;
    if (counts == null) return;
    final ids = {for (final dhikr in category.items) dhikr.id};
    state = AsyncData({
      for (final MapEntry(:key, :value) in counts.entries)
        if (!ids.contains(key)) key: value,
    });
    await ref
        .read(adhkarRepositoryProvider)
        .clearCounts(ref.read(todayProvider), category.items);
  }
}
