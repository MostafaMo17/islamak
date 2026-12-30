import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/theme/app_tokens.dart';
import 'package:sakina/core/theme/app_typography.dart';
import 'package:sakina/core/theme/appearance_controllers.dart';
import 'package:sakina/core/utils/arabic_digits.dart';
import 'package:sakina/features/adhkar/domain/adhkar_models.dart';
import 'package:sakina/features/quran/quran.dart';
import 'package:sakina/shared/widgets/calm_card.dart';

/// One dhikr. The whole card is the counter.
class DhikrCard extends ConsumerWidget {
  const DhikrCard({
    required this.dhikr,
    required this.count,
    required this.onTap,
    super.key,
  });

  final Dhikr dhikr;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final fontSize = ref.watch(readingFontSizeControllerProvider);
    final title = dhikr.titleAr;
    final quranRef = dhikr.quranRef;
    final isComplete = dhikr.isCompleteAt(count);
    return CalmCard(
      onTap: isComplete ? null : onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          if (title != null)
            Text(
              title,
              style: theme.textTheme.titleSmall!.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          if (quranRef != null)
            QuranPassageText(quranRef: quranRef, fontSize: fontSize)
          else
            Text(
              dhikr.textAr!,
              style: theme.textTheme.bodyLarge!.copyWith(
                fontSize: fontSize,
                height: 1.9,
              ),
            ),
          Row(
            children: [
              Expanded(
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(end: count / dhikr.repeatTarget),
                  duration: AppMotion.standard,
                  curve: AppMotion.curve,
                  builder: (_, value, _) => LinearProgressIndicator(
                    value: value,
                    minHeight: 4,
                    color: scheme.secondary,
                    backgroundColor: scheme.outlineVariant,
                    borderRadius: BorderRadius.circular(2),
                    stopIndicatorRadius: 0,
                    trackGap: 0,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              SizedBox(
                height: 28,
                child: isComplete
                    ? Icon(
                        Icons.check_circle,
                        color: scheme.primary,
                        semanticLabel: 'مكتمل',
                      )
                    : Text(
                        '$count / ${dhikr.repeatTarget}'.toArabicDigits(),
                        style: AppTypography.tabular(
                          theme.textTheme.titleMedium!,
                        ),
                      ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
