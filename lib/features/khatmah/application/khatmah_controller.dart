import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sakina/core/constants/mushaf_layout.dart';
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
  KhatmahRepository get _repository => ref.read(khatmahRepositoryProvider);

  @override
  Stream<KhatmahPlan?> build() =>
      ref.watch(khatmahRepositoryProvider).watchActivePlan();

  Future<void> start({
    required String title,
    required int targetDays,
    required int startJuz,
  }) => _repository.start(
    title: title,
    targetDays: targetDays,
    startJuz: startJuz,
  );

  /// Marks everything up to and including [page] as read. Finishes the plan
  /// after the last page of the Mushaf.
  Future<void> readUpTo(KhatmahPlan plan, int page) async {
    await _repository.setCurrentPage(plan.id, page + 1);
    if (page >= MushafLayout.lastPage) await _repository.complete(plan.id);
  }

  /// Takes a mistaken [readUpTo] back.
  Future<void> restorePage(KhatmahPlan plan) =>
      _repository.setCurrentPage(plan.id, plan.currentPage);

  Future<void> archive(KhatmahPlan plan) => _repository.archive(plan.id);
}

final pastKhatmahsProvider = StreamProvider.autoDispose<List<KhatmahPlan>>(
  (ref) => ref.watch(khatmahRepositoryProvider).watchPastPlans(),
);
