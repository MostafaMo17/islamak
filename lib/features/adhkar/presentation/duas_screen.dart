import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/theme/app_tokens.dart';
import 'package:sakina/core/theme/appearance_controllers.dart';
import 'package:sakina/features/adhkar/application/duas_providers.dart';
import 'package:sakina/features/adhkar/domain/adhkar_models.dart';
import 'package:sakina/features/quran/quran.dart';
import 'package:sakina/features/share_card/share_card.dart';
import 'package:sakina/shared/widgets/app_state_view.dart';
import 'package:sakina/shared/widgets/calm_card.dart';
import 'package:sakina/shared/widgets/copy_text.dart';
import 'package:sakina/shared/widgets/favorite_button.dart';
import 'package:sakina/shared/widgets/library_filter_bar.dart';
import 'package:sakina/shared/widgets/library_list.dart';
import 'package:sakina/shared/widgets/reading_font_button.dart';

class DuasScreen extends ConsumerStatefulWidget {
  const DuasScreen({super.key});

  @override
  ConsumerState<DuasScreen> createState() => _DuasScreenState();
}

class _DuasScreenState extends ConsumerState<DuasScreen> {
  LibraryFilter _filter = const LibraryFilter();

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(duasProvider);
    final all = async.value ?? const <Dua>[];
    final duas = filterDuas(all, _filter);
    return Scaffold(
      appBar: AppBar(
        title: const Text('الأدعية'),
        actions: const [ReadingFontButton()],
      ),
      body: LibraryList(
        filterBar: LibraryFilterBar(
          filter: _filter,
          categories: {for (final dua in all) dua.category}.toList(),
          hintText: 'ابحث في الأدعية',
          onChanged: (filter) => setState(() => _filter = filter),
        ),
        emptyState: async.hasError
            ? AppStateView(
                icon: Icons.error_outline,
                title: 'تعذّر تحميل الأدعية',
                actionLabel: 'إعادة المحاولة',
                onAction: () => ref.invalidate(duasProvider),
              )
            : async.isLoading
            ? null
            : AppStateView(
                icon: Icons.search_off_outlined,
                title: _filter.favoritesOnly
                    ? 'لا توجد أدعية مفضلة'
                    : 'لا توجد نتائج',
              ),
        itemCount: duas.length,
        itemBuilder: (_, index) => _DuaCard(duas[index]),
      ),
    );
  }
}

class _DuaCard extends ConsumerWidget {
  const _DuaCard(this.dua);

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
