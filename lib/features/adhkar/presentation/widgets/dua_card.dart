import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/theme/app_tokens.dart';
import 'package:sakina/core/theme/appearance_controllers.dart';
import 'package:sakina/core/utils/clock.dart';
import 'package:sakina/features/adhkar/application/duas_providers.dart';
import 'package:sakina/features/adhkar/domain/adhkar_models.dart';
import 'package:sakina/features/quran/quran.dart';
import 'package:sakina/features/share_card/share_card.dart';
import 'package:sakina/shared/widgets/calm_card.dart';
import 'package:sakina/shared/widgets/copy_text.dart';
import 'package:sakina/shared/widgets/favorite_button.dart';
import 'package:sakina/shared/widgets/section_header.dart';

/// One dua with copy, share as an image, and favourite.
class DuaCard extends ConsumerWidget {
  const DuaCard(this.dua, {super.key});

  final Dua dua;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final fontSize = ref.watch(readingFontSizeControllerProvider);
    final title = dua.titleAr;
    final quranRef = dua.quranRef;
    final text = quranRef == null
        ? dua.textAr
        : ref.watch(quranPassageProvider(quranRef)).value;
    return CalmCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          if (title != null)
            Text(
              title,
              style: theme.textTheme.titleSmall!.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          if (quranRef != null)
            QuranPassageText(quranRef: quranRef, fontSize: fontSize)
          else
            Text(
              dua.textAr!,
              style: theme.textTheme.bodyLarge!.copyWith(
                fontSize: fontSize,
                height: 1.9,
              ),
            ),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              IconButton(
                tooltip: 'نسخ الدعاء',
                icon: const Icon(Icons.copy_outlined, size: 20),
                onPressed: text == null
                    ? null
                    : () => copyText(context, ref, text),
              ),
              IconButton(
                tooltip: 'مشاركة كبطاقة صورة',
                icon: const Icon(Icons.image_outlined, size: 20),
                onPressed: text == null
                    ? null
                    : () => showShareCard(
                        context,
                        ShareCardContent(
                          text: text,
                          caption: title,
                          isQuran: quranRef != null,
                        ),
                      ),
              ),
              FavoriteButton(
                isFavorite: dua.isFavorite,
                onChanged: (isFavorite) => ref
                    .read(duasRepositoryProvider)
                    .setFavorite(dua.id, isFavorite: isFavorite),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Another dua every day, the same one all day long.
class DailyDua extends ConsumerWidget {
  const DailyDua({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final duas = ref.watch(duasProvider).value ?? const <Dua>[];
    if (duas.isEmpty) return const SizedBox.shrink();
    final today = ref.watch(todayProvider);
    final day = DateTime.utc(
      today.year,
      today.month,
      today.day,
    ).difference(DateTime.utc(2025)).inDays;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        const SectionHeader('دعاء اليوم'),
        // 7 shares no factor with most list lengths, so neighbours in the list
        // do not follow each other from day to day.
        DuaCard(duas[day * 7 % duas.length]),
      ],
    );
  }
}
