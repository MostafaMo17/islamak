import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sakina/core/constants/mushaf_layout.dart';
import 'package:sakina/core/utils/arabic_digits.dart';
import 'package:sakina/core/utils/clock.dart';
import 'package:sakina/features/khatmah/application/khatmah_controller.dart';
import 'package:sakina/features/khatmah/domain/khatmah_progress.dart';

typedef KhatmahSummary = ({
  double fraction,
  ({int first, int last})? todayPages,

  /// The next page to read, or `null` when everything is read.
  int? currentPage,
});

/// One line about [summary] for a tile.
String khatmahLabel(KhatmahSummary? summary) => switch (summary) {
  null => 'ابدأ وِردك اليومي',
  (fraction: _, todayPages: null, currentPage: _) => 'أتممت ورد اليوم',
  (fraction: _, todayPages: (:final first, :final last), currentPage: _) =>
    'ورد اليوم: $first – $last'.toArabicDigits(),
};

/// The running khatmah in short, for other screens. `null` without one.
final khatmahSummaryProvider = Provider<KhatmahSummary?>((ref) {
  final plan = ref.watch(khatmahControllerProvider).value;
  if (plan == null) return null;
  final progress = KhatmahProgress(plan, ref.watch(todayProvider));
  return (
    fraction: progress.fraction,
    todayPages: progress.todayPages,
    currentPage: plan.currentPage > MushafLayout.lastPage
        ? null
        : plan.currentPage,
  );
});
