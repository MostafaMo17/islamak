import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sakina/core/database/app_database.dart';
import 'package:sakina/core/utils/clock.dart';
import 'package:sakina/features/khatmah/data/drift_khatmah_repository.dart';
import 'package:sakina/features/khatmah/domain/khatmah_plan.dart';

final khatmahRepositoryProvider = Provider<KhatmahRepository>(
  (ref) => DriftKhatmahRepository(
    ref.watch(appDatabaseProvider).khatmahDao,
    ref.watch(clockProvider),
  ),
);

final khatmahControllerProvider =
    StreamNotifierProvider<KhatmahController, KhatmahPlan?>(
      KhatmahController.new,
    );

class KhatmahController extends StreamNotifier<KhatmahPlan?> {
  @override
  Stream<KhatmahPlan?> build() =>
      ref.watch(khatmahRepositoryProvider).watchActivePlan();

  Future<void> start({required String title, required int targetDays}) => ref
      .read(khatmahRepositoryProvider)
      .start(title: title, targetDays: targetDays);

  Future<void> setCurrentPage(String planId, int page) =>
      ref.read(khatmahRepositoryProvider).setCurrentPage(planId, page);

  Future<void> complete(String planId) =>
      ref.read(khatmahRepositoryProvider).complete(planId);
}
