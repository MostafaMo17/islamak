import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/features/adhkar/application/duas_providers.dart';
import 'package:sakina/features/adhkar/domain/adhkar_models.dart';
import 'package:sakina/features/adhkar/presentation/widgets/dua_card.dart';
import 'package:sakina/shared/widgets/app_state_view.dart';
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
        itemBuilder: (_, index) => DuaCard(duas[index]),
      ),
    );
  }
}
