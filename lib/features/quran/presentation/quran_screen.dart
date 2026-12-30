import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/router/app_routes.dart';
import 'package:sakina/core/theme/app_tokens.dart';
import 'package:sakina/core/utils/arabic_digits.dart';
import 'package:sakina/features/quran/application/quran_library_controller.dart';
import 'package:sakina/features/quran/domain/quran_models.dart';
import 'package:sakina/features/quran/presentation/reader/quran_reader.dart';
import 'package:sakina/features/quran/presentation/widgets/quran_import_sheet.dart';
import 'package:sakina/shared/widgets/app_page.dart';
import 'package:sakina/shared/widgets/app_state_view.dart';
import 'package:sakina/shared/widgets/calm_card.dart';

/// The Mushaf tab: the reader, or how to add the Quran while there is none.
class QuranScreen extends ConsumerWidget {
  const QuranScreen({this.target, super.key});

  final QuranTarget? target;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return switch (ref.watch(quranLibraryProvider)) {
      final QuranReady library => QuranReader(
        target: target,
        onTargetReached: () => context.go(AppRoutes.quran),
        isComplete: library.isComplete,
      ),
      QuranMissing(:final problem) => AppPage(
        title: 'المصحف',
        children: [_MissingCard(problem: problem)],
      ),
      QuranImporting(:final progress) => AppPage(
        title: 'المصحف',
        children: [_ImportingCard(progress: progress)],
      ),
      QuranChecking() => const AppPage(title: 'المصحف', children: []),
    };
  }
}

class _MissingCard extends StatelessWidget {
  const _MissingCard({required this.problem});

  final String? problem;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final problem = this.problem;
    return CalmCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          AppStateView(
            icon: Icons.menu_book_outlined,
            title: 'المصحف جاهز لإضافة نصه الموثّق',
            message:
                'لا يكتب التطبيق أي آية من عنده. أضف الملفات من مصدر موثّق، '
                'ثم تعمل القراءة والبحث والتفسير دون اتصال.',
            actionLabel: 'استيراد ملف',
            onAction: () => showQuranImport(context),
          ),
          if (problem != null)
            Text(
              'الملف المرفق مع التطبيق غير صالح: $problem'.toArabicDigits(),
              style: text.bodySmall,
              textAlign: TextAlign.center,
            ),
          Text(
            'أو ضع هذه الملفات في المشروع وأعد البناء:',
            style: text.titleSmall,
          ),
          for (final path in const [
            'assets/data/quran.json',
            'assets/data/tafsir_muyassar.json',
          ])
            Text(
              path,
              textDirection: TextDirection.ltr,
              textAlign: TextAlign.left,
              style: text.bodySmall,
            ),
        ],
      ),
    );
  }
}

class _ImportingCard extends StatelessWidget {
  const _ImportingCard({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return CalmCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        spacing: AppSpacing.md,
        children: [
          Text('نجهّز المصحف لأول مرة', style: theme.textTheme.titleMedium),
          LinearProgressIndicator(
            value: progress,
            minHeight: 4,
            color: theme.colorScheme.secondary,
            backgroundColor: theme.colorScheme.outlineVariant,
            stopIndicatorRadius: 0,
            trackGap: 0,
          ),
          Text(
            '${(progress * 100).round()}٪'.toArabicDigits(),
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
