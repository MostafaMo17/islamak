import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/theme/app_tokens.dart';
import 'package:sakina/core/theme/appearance_controllers.dart';
import 'package:sakina/features/fiqh/application/fiqh_providers.dart';
import 'package:sakina/features/fiqh/domain/fiqh_entry.dart';
import 'package:sakina/shared/widgets/app_state_view.dart';
import 'package:sakina/shared/widgets/calm_card.dart';
import 'package:sakina/shared/widgets/favorite_button.dart';
import 'package:sakina/shared/widgets/library_filter_bar.dart';
import 'package:sakina/shared/widgets/library_list.dart';
import 'package:sakina/shared/widgets/reading_font_button.dart';

class FiqhScreen extends ConsumerStatefulWidget {
  const FiqhScreen({super.key});

  @override
  ConsumerState<FiqhScreen> createState() => _FiqhScreenState();
}

class _FiqhScreenState extends ConsumerState<FiqhScreen> {
  LibraryFilter _filter = const LibraryFilter();

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(fiqhEntriesProvider);
    final all = async.value ?? const <FiqhEntry>[];
    final entries = filterFiqh(all, _filter);
    return Scaffold(
      appBar: AppBar(
        title: const Text('الفقه المبسط'),
        actions: const [ReadingFontButton()],
      ),
      body: LibraryList(
        header: const _Disclaimer(),
        filterBar: LibraryFilterBar(
          filter: _filter,
          categories: {for (final entry in all) entry.category}.toList(),
          hintText: 'ابحث في المسائل',
          onChanged: (filter) => setState(() => _filter = filter),
        ),
        emptyState: async.hasError
            ? AppStateView(
                icon: Icons.error_outline,
                title: 'تعذّر تحميل المسائل',
                actionLabel: 'إعادة المحاولة',
                onAction: () => ref.invalidate(fiqhEntriesProvider),
              )
            : async.isLoading
            ? null
            : AppStateView(
                icon: Icons.search_off_outlined,
                title: _filter.favoritesOnly
                    ? 'لا توجد مسائل مفضلة'
                    : 'لا توجد نتائج',
              ),
        itemCount: entries.length,
        itemBuilder: (_, index) =>
            _FiqhCard(key: ValueKey(entries[index].id), entry: entries[index]),
      ),
    );
  }
}

class _Disclaimer extends StatelessWidget {
  const _Disclaimer();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return CalmCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, color: theme.colorScheme.tertiary, size: 20),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              'مرجع مبسّط لا يغني عن سؤال أهل العلم. اعرض المسائل المعقدة أو '
              'الخاصة بحالتك على عالم موثوق.',
              style: theme.textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}

class _FiqhCard extends ConsumerWidget {
  const _FiqhCard({required this.entry, super.key});

  final FiqhEntry entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final fontSize = ref.watch(readingFontSizeControllerProvider);
    return CalmCard(
      padding: EdgeInsets.zero,
      child: ExpansionTile(
        shape: const Border(),
        title: Text(entry.title, style: theme.textTheme.titleMedium),
        subtitle: Text(entry.category, style: theme.textTheme.bodySmall),
        childrenPadding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          0,
          AppSpacing.md,
          AppSpacing.sm,
        ),
        expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            entry.content,
            style: theme.textTheme.bodyLarge!.copyWith(fontSize: fontSize),
          ),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: FavoriteButton(
              isFavorite: entry.isFavorite,
              onChanged: (isFavorite) => ref
                  .read(fiqhRepositoryProvider)
                  .setFavorite(entry.id, isFavorite: isFavorite),
            ),
          ),
        ],
      ),
    );
  }
}
