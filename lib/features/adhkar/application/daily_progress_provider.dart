import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sakina/features/adhkar/application/adhkar_providers.dart';
import 'package:sakina/features/adhkar/application/tasbih_controller.dart';
import 'package:sakina/features/adhkar/domain/adhkar_models.dart';

/// How many adhkar of all categories are done today. `null` while loading.
final adhkarProgressProvider = Provider<({int done, int total})?>((ref) {
  final library = ref.watch(adhkarLibraryProvider).value;
  final counts = ref.watch(adhkarCountsProvider).value;
  if (library == null || counts == null) return null;
  int sum(int Function(AdhkarCategory) of) =>
      library.fold(0, (sum, category) => sum + of(category));
  return (
    done: sum((category) => category.completedIn(counts)),
    total: sum((category) => category.items.length),
  );
});

/// Everything ever counted on the tasbih, over all phrases.
final tasbihTotalProvider = Provider<int>(
  (ref) =>
      ref
          .watch(tasbihControllerProvider)
          .value
          ?.sessions
          .fold<int>(0, (sum, session) => sum + session.lifetimeCount) ??
      0,
);
