final class KhatmahPlan {
  const KhatmahPlan({
    required this.id,
    required this.title,
    required this.startDate,
    required this.targetDays,
    required this.startJuz,
    required this.currentPage,
  });

  final String id;
  final String title;
  final DateTime startDate;
  final int targetDays;
  final int startJuz;
  final int currentPage;
}

abstract interface class KhatmahRepository {
  /// `null` when no khatmah is in progress.
  Stream<KhatmahPlan?> watchActivePlan();

  /// Replaces the active plan, if any.
  Future<void> start({
    required String title,
    required int targetDays,
    int startJuz = 1,
    int startPage = 1,
  });

  Future<void> setCurrentPage(String planId, int page);
  Future<void> complete(String planId);
}
