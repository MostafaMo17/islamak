import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/theme/app_tokens.dart';
import 'package:sakina/core/theme/app_typography.dart';
import 'package:sakina/core/theme/mushaf_theme.dart';
import 'package:sakina/core/utils/arabic_digits.dart';
import 'package:sakina/features/quran/application/quran_providers.dart';
import 'package:sakina/features/quran/domain/quran_models.dart';

/// Name of a surah at its first ayah, with the basmala below where it belongs.
class SurahBanner extends ConsumerWidget {
  const SurahBanner({
    required this.firstAyah,
    required this.colors,
    required this.fontSize,
    super.key,
  });

  final Ayah firstAyah;
  final MushafThemeColors colors;
  final double fontSize;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final surah = ref.watch(surahsProvider).value?[firstAyah.surahId];
    final basmala = ref.watch(basmalaProvider).value;
    return Column(
      children: [
        Container(
          width: double.infinity,
          margin: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          padding: const EdgeInsets.all(AppSpacing.sm),
          decoration: BoxDecoration(
            color: colors.marker.withValues(alpha: 0.08),
            border: Border.all(color: colors.marker),
            borderRadius: BorderRadius.circular(AppRadius.field),
          ),
          child: surah == null
              ? null
              : Column(
                  children: [
                    Text(
                      'سورة ${surah.nameAr}',
                      style: text.titleMedium!.copyWith(color: colors.ink),
                      textAlign: TextAlign.center,
                    ),
                    Text(
                      '${surah.revelationType.labelAr}، '
                              '${surah.ayahCount} آية'
                          .toArabicDigits(),
                      style: text.labelSmall!.copyWith(color: colors.ink),
                    ),
                  ],
                ),
        ),
        if (basmala != null && needsBasmala(firstAyah, basmala))
          Text(
            basmala,
            style: AppTypography.quran(fontSize: fontSize, color: colors.ink),
            textAlign: TextAlign.center,
          ),
      ],
    );
  }
}
