import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/constants/app_enums.dart';
import 'package:sakina/core/router/app_routes.dart';
import 'package:sakina/core/theme/app_tokens.dart';
import 'package:sakina/core/theme/app_typography.dart';
import 'package:sakina/core/theme/mushaf_theme.dart';
import 'package:sakina/core/utils/arabic_digits.dart';
import 'package:sakina/features/quran/application/quran_library_controller.dart';
import 'package:sakina/features/quran/domain/quran_models.dart';
import 'package:sakina/features/quran/presentation/reader/mushaf_ornaments.dart';
import 'package:sakina/features/quran/presentation/reader/quran_reader.dart';
import 'package:sakina/features/quran/presentation/widgets/quran_import_sheet.dart';
import 'package:sakina/shared/widgets/app_page.dart';
import 'package:sakina/shared/widgets/app_state_view.dart';
import 'package:sakina/shared/widgets/calm_card.dart';
import 'package:sakina/shared/widgets/thin_progress_bar.dart';

/// The Mushaf tab: the reader, once the Quran is in the database.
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
      QuranImporting(:final progress) => _PreparingScreen(progress: progress),
      QuranChecking() => const _PreparingScreen(progress: null),
    };
  }
}

/// Only when the files inside the app are missing or damaged.
class _MissingCard extends ConsumerWidget {
  const _MissingCard({required this.problem});

  final String? problem;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final problem = this.problem;
    return CalmCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          AppStateView(
            icon: Icons.menu_book_outlined,
            title: 'تعذّر تجهيز المصحف',
            message: problem == null
                ? 'لم نجد ملف المصحف في هذه النسخة. ثبّت آخر إصدار من التطبيق.'
                : 'ملف المصحف غير صالح: $problem'.toArabicDigits(),
            actionLabel: 'إعادة المحاولة',
            onAction: () => ref.invalidate(quranLibraryProvider),
          ),
          TextButton(
            onPressed: () => showQuranImport(context),
            child: const Text('استيراد ملف'),
          ),
        ],
      ),
    );
  }
}

/// The first launch, while the bundled Quran goes into the database.
class _PreparingScreen extends StatelessWidget {
  const _PreparingScreen({required this.progress});

  /// `null` before there is anything to show: usually this lasts one frame.
  final double? progress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = MushafThemeColors.of(
      theme.brightness == Brightness.dark
          ? MushafReadingTheme.night
          : MushafReadingTheme.paper,
    );
    final progress = this.progress;
    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xs),
          child: CustomPaint(
            painter: MushafFramePainter(
              gold: colors.marker,
              paper: colors.background,
            ),
            child: progress == null
                ? const SizedBox.expand()
                : Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      child: Column(
                        spacing: AppSpacing.md,
                        children: [
                          Icon(
                            Icons.menu_book_outlined,
                            size: 48,
                            color: colors.marker,
                          ),
                          Text(
                            'جاري تجهيز المصحف الشريف...',
                            style: theme.textTheme.titleMedium!.copyWith(
                              color: colors.ink,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(
                            width: 200,
                            child: ThinProgressBar(progress),
                          ),
                          Text(
                            '${(progress * 100).round()}٪'.toArabicDigits(),
                            style: AppTypography.tabular(
                              theme.textTheme.titleLarge!,
                            ).copyWith(color: colors.ink),
                          ),
                          Text(
                            'مرة واحدة فقط، ثم يعمل دون اتصال.',
                            style: theme.textTheme.bodySmall,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
