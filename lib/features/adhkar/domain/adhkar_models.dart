import 'package:sakina/core/constants/quran_ref.dart';

final class AdhkarCategory {
  const AdhkarCategory({
    required this.id,
    required this.slug,
    required this.titleAr,
    required this.items,
  });

  final int id;

  /// `morning`, `evening`, `sleep`, `after_prayer`, `waking`, `general`.
  final String slug;
  final String titleAr;
  final List<Dhikr> items;

  int completedIn(Map<int, int> counts) =>
      items.where((dhikr) => dhikr.isCompleteAt(counts[dhikr.id] ?? 0)).length;
}

/// Has either [textAr] or [quranRef].
final class Dhikr {
  const Dhikr({
    required this.id,
    required this.repeatTarget,
    this.titleAr,
    this.textAr,
    this.quranRef,
    this.reference,
  });

  final int id;
  final int repeatTarget;

  /// The occasion, or the name of the Quran passage.
  final String? titleAr;
  final String? textAr;
  final QuranRef? quranRef;
  final String? reference;

  bool isCompleteAt(int count) => count >= repeatTarget;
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

/// Has either [textAr] or [quranRef].
final class Dua {
  const Dua({
    required this.id,
    required this.category,
    required this.isFavorite,
    this.titleAr,
    this.textAr,
    this.quranRef,
    this.reference,
  });

  final int id;
  final String category;
  final bool isFavorite;
  final String? titleAr;
  final String? textAr;
  final QuranRef? quranRef;
  final String? reference;
}
