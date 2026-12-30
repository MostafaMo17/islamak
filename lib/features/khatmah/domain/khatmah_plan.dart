import 'package:sakina/core/constants/mushaf_layout.dart';

final class KhatmahPlan {
  const KhatmahPlan({
    required this.id,
    required this.title,
    required this.startDate,
    required this.targetDays,
    required this.startJuz,
    required this.currentPage,
    this.completedAt,
  });

  final String id;
  final String title;
  final DateTime startDate;
  final int targetDays;
  final int startJuz;

  /// The next page to read. One past the last page when everything is read.
  final int currentPage;

  /// `null` while active, and for a plan that was archived unfinished.
  final DateTime? completedAt;

  int get startPage => MushafLayout.juzStartPage(startJuz);
  int get totalPages => MushafLayout.lastPage - startPage + 1;
}

abstract interface class KhatmahRepository {
  /// `null` when no khatmah is in progress.
  Stream<KhatmahPlan?> watchActivePlan();

  /// Finished and archived plans, newest first.
  Stream<List<KhatmahPlan>> watchPastPlans();

  /// Replaces the active plan, if any.
  Future<void> start({
    required String title,
    required int targetDays,
    int startJuz = 1,
  });

  Future<void> setCurrentPage(String planId, int page);

  /// Stops the plan without finishing it.
  Future<void> archive(String planId);
  Future<void> complete(String planId);
}
