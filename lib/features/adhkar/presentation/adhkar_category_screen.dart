import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/theme/app_tokens.dart';
import 'package:sakina/core/utils/arabic_digits.dart';
import 'package:sakina/features/adhkar/application/adhkar_providers.dart';
import 'package:sakina/features/adhkar/domain/adhkar_models.dart';
import 'package:sakina/features/adhkar/presentation/widgets/dhikr_card.dart';
import 'package:sakina/shared/widgets/app_state_view.dart';
import 'package:sakina/shared/widgets/confirm_dialog.dart';
import 'package:sakina/shared/widgets/reading_font_button.dart';

class AdhkarCategoryScreen extends ConsumerWidget {
  const AdhkarCategoryScreen({required this.slug, super.key});

  final String slug;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final library = ref.watch(adhkarLibraryProvider);
    final category = library.value?.where((c) => c.slug == slug).firstOrNull;
    return Scaffold(
      appBar: AppBar(
        title: Text(category?.titleAr ?? 'الأذكار'),
        actions: [
          const ReadingFontButton(),
          IconButton(
            tooltip: 'إعادة تصفير القسم',
            icon: const Icon(Icons.replay_outlined),
            onPressed: category == null
                ? null
                : () => _confirmReset(context, ref, category),
          ),
        ],
      ),
      body: category != null
          ? _DhikrList(category: category)
          : library.isLoading
          ? const SizedBox.shrink()
          : const Center(
              child: AppStateView(
                icon: Icons.search_off_outlined,
                title: 'هذا القسم غير موجود',
              ),
            ),
    );
  }

  Future<void> _confirmReset(
    BuildContext context,
    WidgetRef ref,
    AdhkarCategory category,
  ) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'تصفير ${category.titleAr}؟',
      message: 'يعود عدّ اليوم في هذا القسم إلى الصفر.',
      confirmLabel: 'تصفير',
    );
    if (confirmed) {
      await ref.read(adhkarCountsProvider.notifier).reset(category);
    }
  }
}

class _DhikrList extends ConsumerStatefulWidget {
  const _DhikrList({required this.category});

  final AdhkarCategory category;

  @override
  ConsumerState<_DhikrList> createState() => _DhikrListState();
}

class _DhikrListState extends ConsumerState<_DhikrList> {
  final Map<int, GlobalKey> _keys = {};

  void _count(Dhikr dhikr) {
    final completed = ref.read(adhkarCountsProvider.notifier).countOnce(dhikr);
    if (completed && ref.read(adhkarAutoAdvanceProvider)) _advanceFrom(dhikr);
  }

  /// Scrolls to the next unfinished dhikr below this one.
  void _advanceFrom(Dhikr dhikr) {
    final counts = ref.read(adhkarCountsProvider).value ?? const {};
    final items = widget.category.items;
    final next = items
        .skip(items.indexOf(dhikr) + 1)
        .where((item) => !item.isCompleteAt(counts[item.id] ?? 0))
        .firstOrNull;
    final target = _keys[next?.id]?.currentContext;
    if (target != null) {
      Scrollable.ensureVisible(
        target,
        alignment: 0.1,
        duration: AppMotion.standard,
        curve: AppMotion.curve,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final category = widget.category;
    final counts = ref.watch(adhkarCountsProvider).value ?? const {};
    final completed = category.completedIn(counts);
    final isDone = completed == category.items.length;
    // Not a lazy list: auto-advance needs every card to have a position, and a
    // category has a dozen or two.
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          _Summary(completed: completed, total: category.items.length),
          for (final dhikr in category.items)
            DhikrCard(
              key: _keys[dhikr.id] ??= GlobalKey(),
              dhikr: dhikr,
              count: counts[dhikr.id] ?? 0,
              onTap: () => _count(dhikr),
            ),
          if (isDone)
            AppStateView(
              icon: Icons.check_circle_outline,
              title: 'أتممت ${category.titleAr}',
              message: 'تقبّل الله منك.',
            ),
        ],
      ),
    );
  }
}

class _Summary extends ConsumerWidget {
  const _Summary({required this.completed, required this.total});

  final int completed;
  final int total;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Text(
          '$completed / $total'.toArabicDigits(),
          style: theme.textTheme.titleMedium,
          // Reads "4 / 12" from right to left like the rest of the line.
          textDirection: TextDirection.rtl,
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            'الانتقال التلقائي',
            style: theme.textTheme.bodySmall,
            textAlign: TextAlign.end,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Switch(
          value: ref.watch(adhkarAutoAdvanceProvider),
          onChanged: ref.read(adhkarAutoAdvanceProvider.notifier).set,
        ),
      ],
    );
  }
}
