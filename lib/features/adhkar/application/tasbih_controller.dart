import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sakina/core/database/app_database.dart';
import 'package:sakina/core/utils/clock.dart';
import 'package:sakina/features/adhkar/data/drift_adhkar_repositories.dart';
import 'package:sakina/features/adhkar/domain/adhkar_models.dart';
import 'package:sakina/features/adhkar/domain/adhkar_repositories.dart';

final tasbihRepositoryProvider = Provider<TasbihRepository>(
  (ref) => DriftTasbihRepository(
    ref.watch(appDatabaseProvider).adhkarDao,
    ref.watch(clockProvider),
  ),
);

final tasbihControllerProvider =
    StreamNotifierProvider<TasbihController, List<TasbihSession>>(
      TasbihController.new,
    );

/// The database is the only state: every count is saved as it happens, so
/// closing the app never loses one.
class TasbihController extends StreamNotifier<List<TasbihSession>> {
  @override
  Stream<List<TasbihSession>> build() =>
      ref.watch(tasbihRepositoryProvider).watchSessions();

  Future<int> create({required String label, required int target}) =>
      ref.read(tasbihRepositoryProvider).create(label: label, target: target);

  Future<void> increment(int id) =>
      ref.read(tasbihRepositoryProvider).increment(id);

  Future<void> reset(int id) => ref.read(tasbihRepositoryProvider).reset(id);
}
