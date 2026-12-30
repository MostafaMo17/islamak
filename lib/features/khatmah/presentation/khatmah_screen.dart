import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/router/app_routes.dart';
import 'package:sakina/core/services/haptics_service.dart';
import 'package:sakina/core/theme/app_tokens.dart';
import 'package:sakina/core/theme/app_typography.dart';
import 'package:sakina/core/utils/arabic_digits.dart';
import 'package:sakina/core/utils/clock.dart';
import 'package:sakina/features/khatmah/application/khatmah_controller.dart';
import 'package:sakina/features/khatmah/domain/khatmah_plan.dart';
import 'package:sakina/features/khatmah/domain/khatmah_progress.dart';
import 'package:sakina/features/khatmah/presentation/widgets/new_khatmah_sheet.dart';
import 'package:sakina/shared/widgets/app_page.dart';
import 'package:sakina/shared/widgets/app_state_view.dart';
import 'package:sakina/shared/widgets/calm_card.dart';
import 'package:sakina/shared/widgets/confirm_dialog.dart';
import 'package:sakina/shared/widgets/progress_ring.dart';
import 'package:sakina/shared/widgets/section_header.dart';

class KhatmahScreen extends ConsumerWidget {
  const KhatmahScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final active = ref.watch(khatmahControllerProvider);
    final past = ref.watch(pastKhatmahsProvider).value ?? const <KhatmahPlan>[];
    final plan = active.value;
    return AppPage(
      title: 'خطة الختمة',
      children: [
        if (plan != null)
          _Dashboard(progress: KhatmahProgress(plan, ref.watch(todayProvider)))
        else if (active.hasValue)
          CalmCard(
            child: AppStateView(
              icon: Icons.event_note_outlined,
              title: 'وِردك اليومي',
              message: 'خطة تقسّم المصحف على الأيام التي تختارها.',
              actionLabel: 'ابدأ ختمة جديدة',
              onAction: () => showNewKhatmahSheet(context),
            ),
          ),
        if (past.isNotEmpty) const SectionHeader('الختمات السابقة'),
        for (final plan in past) _PastPlan(plan),
      ],
    );
  }
}

class _Dashboard extends ConsumerWidget {
  const _Dashboard({required this.progress});

  final KhatmahProgress progress;

  KhatmahPlan get _plan => progress.plan;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final pages = progress.todayPages;
    final percent = (progress.fraction * 100).floor();
    final status = switch (progress.status) {
      KhatmahStatus.behind => 'متأخر',
      KhatmahStatus.onTrack => 'على المسار',
      KhatmahStatus.ahead => 'متقدم',
    };
    return CalmCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          Text(
            _plan.title,
            style: theme.textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          Center(
            child: SizedBox.square(
              dimension: 150,
              child: ProgressRing(
                progress: progress.fraction,
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '$percent٪'.toArabicDigits(),
                      style: AppTypography.countdown(context),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Text(
            'اليوم ${progress.dayNumber} من ${_plan.targetDays} · $status'
                .toArabicDigits(),
            style: theme.textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
          Text(
            pages == null
                ? 'أتممت ورد اليوم'
                : 'ورد اليوم: ص ${pages.first} – ص ${pages.last}'
                      .toArabicDigits(),
            style: AppTypography.tabular(theme.textTheme.titleMedium!),
            textAlign: TextAlign.center,
          ),
          if (pages != null)
            FilledButton(
              onPressed: () => _finishToday(context, ref, pages.last),
              child: const Text('أتممت ورد اليوم'),
            ),
          OutlinedButton(
            onPressed: () => context.go(AppRoutes.quranPage(_plan.currentPage)),
            child: const Text('افتح في المصحف'),
          ),
          TextButton(
            onPressed: () => _confirmArchive(context, ref),
            child: const Text('إيقاف الخطة'),
          ),
        ],
      ),
    );
  }

  Future<void> _finishToday(
    BuildContext context,
    WidgetRef ref,
    int last,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final controller = ref.read(khatmahControllerProvider.notifier);
    ref.read(hapticsServiceProvider).success().ignore();
    final plan = _plan;
    await controller.readUpTo(plan, last);
    final isFinished = last >= plan.startPage + plan.totalPages - 1;
    messenger
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(
            isFinished ? 'أتممت الختمة، تقبّل الله منك.' : 'سُجّل ورد اليوم.',
          ),
          action: isFinished
              ? null
              : SnackBarAction(
                  label: 'تراجع',
                  onPressed: () => controller.restorePage(plan),
                ),
        ),
      );
  }

  Future<void> _confirmArchive(BuildContext context, WidgetRef ref) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'إيقاف الخطة؟',
      message:
          'تنتقل «${_plan.title}» إلى الختمات السابقة، ولا يمكن استئنافها.',
      confirmLabel: 'إيقاف',
    );
    if (confirmed) {
      await ref.read(khatmahControllerProvider.notifier).archive(_plan);
    }
  }
}

class _PastPlan extends StatelessWidget {
  const _PastPlan(this.plan);

  final KhatmahPlan plan;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final completedAt = plan.completedAt;
    final detail = completedAt == null
        ? 'توقفت عند صفحة ${plan.currentPage}'
        : 'اكتملت في ${completedAt.day}/${completedAt.month}/${completedAt.year}';
    return CalmCard(
      child: Row(
        children: [
          Icon(
            completedAt == null
                ? Icons.pause_circle_outline
                : Icons.check_circle_outline,
            color: theme.colorScheme.primary,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(plan.title, style: theme.textTheme.titleMedium),
                Text(detail.toArabicDigits(), style: theme.textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
