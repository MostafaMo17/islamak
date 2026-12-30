import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/constants/app_constants.dart';
import 'package:sakina/core/constants/mushaf_layout.dart';
import 'package:sakina/core/theme/app_tokens.dart';
import 'package:sakina/core/theme/app_typography.dart';
import 'package:sakina/core/theme/bookmark_colors.dart';
import 'package:sakina/core/utils/arabic_digits.dart';
import 'package:sakina/features/quran/application/quran_providers.dart';
import 'package:sakina/features/quran/domain/quran_models.dart';
import 'package:sakina/shared/widgets/app_bottom_sheet.dart';
import 'package:sakina/shared/widgets/app_state_view.dart';
import 'package:sakina/shared/widgets/subtle_geometric_backdrop.dart';

/// Surahs, juz, bookmarks and search. Returns where to go.
Future<QuranTarget?> showQuranIndex(BuildContext context) =>
    showAppBottomSheet<QuranTarget>(
      context,
      title: 'الفهرس',
      fullHeight: true,
      builder: (_) => const _QuranIndex(),
    );

class _QuranIndex extends StatelessWidget {
  const _QuranIndex();

  @override
  Widget build(BuildContext context) {
    return const DefaultTabController(
      length: 4,
      child: Column(
        children: [
          TabBar(
            labelPadding: EdgeInsets.symmetric(horizontal: AppSpacing.xs),
            tabs: [
              Tab(text: 'السور'),
              Tab(text: 'الأجزاء'),
              Tab(text: 'العلامات'),
              Tab(text: 'بحث'),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [_SurahList(), _JuzList(), _BookmarkList(), _Search()],
            ),
          ),
        ],
      ),
    );
  }
}

/// A number inside a gold eight-pointed star, like in the index of a Mushaf.
class _NumberStar extends StatelessWidget {
  const _NumberStar(this.number);

  final int number;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox.square(
      dimension: 40,
      child: CustomPaint(
        painter: _StarPainter(theme.colorScheme.secondary),
        child: Center(
          child: MediaQuery.withNoTextScaling(
            child: Text(
              '$number'.toArabicDigits(),
              style: theme.textTheme.labelSmall!.copyWith(
                color: theme.colorScheme.onSurface,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StarPainter extends CustomPainter {
  const _StarPainter(this.gold);

  final Color gold;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(
      eightPointStar(size.center(Offset.zero), size.shortestSide / 2 - 1),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = gold,
    );
  }

  @override
  bool shouldRepaint(_StarPainter oldDelegate) => oldDelegate.gold != gold;
}

class _SurahList extends ConsumerWidget {
  const _SurahList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final surahs = ref.watch(surahsProvider).value?.values.toList();
    return ListView.builder(
      itemCount: surahs?.length ?? 0,
      itemBuilder: (context, index) {
        final surah = surahs![index];
        return ListTile(
          contentPadding: EdgeInsets.zero,
          leading: _NumberStar(surah.id),
          title: Text('سورة ${surah.nameAr}'),
          subtitle: Text(
            '${surah.revelationType.labelAr}، ${surah.ayahCount} آية'
                .toArabicDigits(),
          ),
          trailing: Text('صفحة ${surah.startPage}'.toArabicDigits()),
          onTap: () =>
              Navigator.pop(context, QuranTarget(page: surah.startPage)),
        );
      },
    );
  }
}

class _JuzList extends StatelessWidget {
  const _JuzList();

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: AppConstants.totalJuz,
      itemBuilder: (context, index) {
        final page = MushafLayout.juzStartPage(index + 1);
        return ListTile(
          contentPadding: EdgeInsets.zero,
          leading: _NumberStar(index + 1),
          title: Text('الجزء ${index + 1}'.toArabicDigits()),
          trailing: Text('صفحة $page'.toArabicDigits()),
          onTap: () => Navigator.pop(context, QuranTarget(page: page)),
        );
      },
    );
  }
}

class _BookmarkList extends ConsumerWidget {
  const _BookmarkList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookmarks = ref.watch(ayahBookmarksProvider).value ?? const [];
    final surahs = ref.watch(surahsProvider).value;
    if (bookmarks.isEmpty) {
      return const SingleChildScrollView(
        child: AppStateView(
          icon: Icons.bookmark_outline,
          title: 'لا توجد علامات بعد',
          message: 'اضغط على أي آية لإضافة علامة.',
        ),
      );
    }
    return ListView(
      children: [
        for (final bookmark in bookmarks)
          ListTile(
            leading: Icon(Icons.bookmark, color: bookmark.tag.color),
            title: Text(
              '${surahs?[bookmark.surahId]?.nameAr ?? 'سورة ${bookmark.surahId}'}'
                      '، الآية ${bookmark.ayahId % 1000}'
                  .toArabicDigits(),
            ),
            subtitle: Text(
              bookmark.note ?? 'صفحة ${bookmark.page}'.toArabicDigits(),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: IconButton(
              tooltip: 'حذف العلامة',
              icon: const Icon(Icons.delete_outline),
              onPressed: () =>
                  ref.read(quranRepositoryProvider).removeBookmark(bookmark.id),
            ),
            onTap: () => Navigator.pop(
              context,
              QuranTarget(page: bookmark.page, ayahId: bookmark.ayahId),
            ),
          ),
      ],
    );
  }
}

class _Search extends ConsumerStatefulWidget {
  const _Search();

  @override
  ConsumerState<_Search> createState() => _SearchState();
}

class _SearchState extends ConsumerState<_Search>
    with AutomaticKeepAliveClientMixin {
  String _query = '';
  List<AyahSearchHit>? _latest;

  /// Keeps the query while looking at another tab.
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final theme = Theme.of(context);
    final hits = _latest =
        ref.watch(quranSearchProvider(_query)).value ?? _latest;
    return Column(
      children: [
        const SizedBox(height: AppSpacing.md),
        TextField(
          textInputAction: TextInputAction.search,
          decoration: const InputDecoration(
            hintText: 'ابحث في الآيات بدون تشكيل',
            prefixIcon: Icon(Icons.search),
          ),
          onChanged: (query) => setState(() => _query = query),
        ),
        Expanded(
          child: hits == null || (hits.isEmpty && _query.trim().isEmpty)
              ? const SizedBox.shrink()
              : hits.isEmpty
              ? const SingleChildScrollView(
                  child: AppStateView(
                    icon: Icons.search_off_outlined,
                    title: 'لا توجد نتائج',
                  ),
                )
              : ListView.separated(
                  itemCount: hits.length,
                  separatorBuilder: (_, _) => const Divider(),
                  itemBuilder: (context, index) {
                    final AyahSearchHit(:ayah, :surahNameAr) = hits[index];
                    return ListTile(
                      title: Text(
                        ayah.textUthmani,
                        maxLines: 2,
                        // The Quran font has no ellipsis.
                        overflow: TextOverflow.fade,
                        style: AppTypography.quran(
                          fontSize: 18,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                      subtitle: Text(
                        '$surahNameAr، الآية ${ayah.number}، صفحة ${ayah.page}'
                            .toArabicDigits(),
                      ),
                      onTap: () => Navigator.pop(
                        context,
                        QuranTarget(page: ayah.page, ayahId: ayah.id),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
