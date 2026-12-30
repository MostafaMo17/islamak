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

/// One phrase with its own count and target.
final class TasbihSession {
  const TasbihSession({
    required this.id,
    required this.label,
    required this.target,
    required this.count,
    required this.lifetimeCount,
    this.isCustom = false,
  });

  final int id;
  final String label;

  /// Added by the user, so it can be deleted.
  final bool isCustom;

  /// 33, 99, or 0 for an open count.
  final int target;

  /// Keeps growing past [target]: the ring starts a new round, the count
  /// does not start over.
  final int count;
  final int lifetimeCount;

  int get completedRounds => target == 0 ? 0 : count ~/ target;

  /// Whether the last tap finished a round.
  bool get isRoundComplete => target > 0 && count > 0 && count % target == 0;

  /// 0 to 1 within the current round. A finished round stays full.
  double get roundProgress {
    if (target == 0 || count == 0) return 0;
    return ((count - 1) % target + 1) / target;
  }

  TasbihSession copyWith({int? target, int? count, int? lifetimeCount}) =>
      TasbihSession(
        id: id,
        label: label,
        target: target ?? this.target,
        count: count ?? this.count,
        lifetimeCount: lifetimeCount ?? this.lifetimeCount,
        isCustom: isCustom,
      );
}

final class TasbihState {
  const TasbihState({required this.sessions, required this.activeId});

  final List<TasbihSession> sessions;
  final int activeId;

  TasbihSession get active => sessions.firstWhere((s) => s.id == activeId);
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
