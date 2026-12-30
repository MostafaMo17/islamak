final class AdhkarCategory {
  const AdhkarCategory({
    required this.id,
    required this.slug,
    required this.titleAr,
  });

  final int id;

  /// `morning`, `evening`, ...
  final String slug;
  final String titleAr;
}

final class Dhikr {
  const Dhikr({
    required this.id,
    required this.textAr,
    required this.repeatTarget,
    this.reference,
  });

  final int id;
  final String textAr;
  final int repeatTarget;
  final String? reference;
}

final class DhikrProgress {
  const DhikrProgress({required this.count, required this.completed});

  final int count;
  final bool completed;
}

final class TasbihSession {
  const TasbihSession({
    required this.id,
    required this.label,
    required this.target,
    required this.count,
    required this.lifetimeCount,
  });

  final int id;
  final String label;

  /// 33, 99, or 0 for an open count.
  final int target;
  final int count;
  final int lifetimeCount;

  bool get isTargetReached => target > 0 && count >= target;
}

final class Dua {
  const Dua({
    required this.id,
    required this.category,
    required this.textAr,
    required this.isFavorite,
    this.reference,
  });

  final int id;
  final String category;
  final String textAr;
  final bool isFavorite;
  final String? reference;
}
