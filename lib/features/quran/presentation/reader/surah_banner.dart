import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/theme/app_tokens.dart';
import 'package:sakina/core/theme/app_typography.dart';
import 'package:sakina/core/theme/mushaf_theme.dart';
import 'package:sakina/core/utils/arabic_digits.dart';
import 'package:sakina/features/quran/application/quran_providers.dart';
import 'package:sakina/features/quran/domain/quran_models.dart';
import 'package:sakina/features/quran/presentation/reader/mushaf_ornaments.dart';

/// Name of a surah in its cartouche, with where it was revealed on the right and
/// how many ayahs it has on the left, as in print.
class SurahTitle extends ConsumerWidget {
  const SurahTitle({
    required this.surahId,
    required this.colors,
    required this.height,
    super.key,
  });

  final int surahId;
  final MushafThemeColors colors;
  final double height;

  /// Long names get smaller instead of pushing the others out.
  static Widget _part(
    String text,
    TextStyle style,
    AlignmentDirectional alignment, {
    int flex = 1,
  }) => Expanded(
    flex: flex,
    child: FittedBox(
      fit: BoxFit.scaleDown,
      alignment: alignment,
      child: Text(text, style: style, maxLines: 1),
    ),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final surah = ref.watch(surahsProvider).value?[surahId];
    final side = Theme.of(context).textTheme.labelSmall!
        .copyWith(color: colors.ink, fontSize: height * 0.28, height: 1.2);
    return SizedBox(
      width: double.infinity,
      height: height,
      child: CustomPaint(
        painter: CartouchePainter(colors.marker),
        child: surah == null
            ? null
            : Padding(
                padding: EdgeInsets.symmetric(horizontal: height * 0.75),
                // The title is as tall as the page allows, whatever the system
                // text size.
                child: MediaQuery.withNoTextScaling(
                  child: Row(
                    children: [
                      _part(
                        surah.revelationType.labelAr,
                        side,
                        AlignmentDirectional.centerStart,
                      ),
                      _part(
                        'سورة ${surah.nameAr}',
                        AppTypography.quran(
                          fontSize: height * 0.48,
                          color: colors.ink,
                        ).copyWith(height: 1.2),
                        AlignmentDirectional.center,
                        flex: 2,
                      ),
                      _part(
                        'آياتها ${surah.ayahCount}'.toArabicDigits(),
                        side,
                        AlignmentDirectional.centerEnd,
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}

/// Title and basmala above the first ayah of flowing text.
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
    final basmala = ref.watch(basmalaProvider).value;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          child: SurahTitle(
            surahId: firstAyah.surahId,
            colors: colors,
            height: 52,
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
