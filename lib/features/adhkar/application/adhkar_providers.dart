import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sakina/core/database/app_database.dart';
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

final duasRepositoryProvider = Provider<DuasRepository>(
  (ref) => DriftDuasRepository(ref.watch(appDatabaseProvider).adhkarDao),
);

final adhkarCategoriesProvider = FutureProvider<List<AdhkarCategory>>(
  (ref) => ref.watch(adhkarRepositoryProvider).categories(),
);

final adhkarItemsProvider = FutureProvider.autoDispose.family<List<Dhikr>, int>(
  (ref, categoryId) => ref.watch(adhkarRepositoryProvider).itemsOf(categoryId),
);

final adhkarProgressProvider = StreamProvider.autoDispose
    .family<Map<int, DhikrProgress>, DateTime>(
      (ref, day) => ref.watch(adhkarRepositoryProvider).watchProgress(day),
    );

final duasProvider = StreamProvider.autoDispose<List<Dua>>(
  (ref) => ref.watch(duasRepositoryProvider).watchDuas(),
);
