import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/theme/app_tokens.dart';
import 'package:sakina/core/theme/app_typography.dart';
import 'package:sakina/core/theme/mushaf_theme.dart';
import 'package:sakina/features/quran/application/quran_providers.dart';
import 'package:sakina/features/quran/domain/quran_models.dart';
import 'package:sakina/features/quran/presentation/reader/ayah_paragraph.dart';
import 'package:sakina/features/quran/presentation/reader/surah_banner.dart';

/// One surah as a scrolling list of ayahs, opened at any ayah.
class SurahReader extends ConsumerStatefulWidget {
  const SurahReader({
    required this.surahId,
    required this.startAyahId,
    required this.controller,
    required this.colors,
    required this.fontSize,
    required this.highlightedAyahId,
    required this.onAyahTap,
    required this.onAyahLongPress,
    required this.onPageReached,
    required this.onSurahSelected,
    super.key,
  });

  final int surahId;

  /// The ayah at the top when it opens; the beginning when not in this surah.
  final int? startAyahId;
  final ScrollController controller;
  final MushafThemeColors colors;
  final double fontSize;
  final int? highlightedAyahId;
  final ValueChanged<Ayah> onAyahTap;
  final ValueChanged<Ayah> onAyahLongPress;

  /// The Mushaf page of the ayah now at the top.
  final ValueChanged<int> onPageReached;
  final ValueChanged<int> onSurahSelected;

  @override
  ConsumerState<SurahReader> createState() => _SurahReaderState();
}

class _SurahReaderState extends ConsumerState<SurahReader> {
  /// The list grows in both directions from here, so opening ayah 200 does not
  /// lay out the 199 before it.
  static const Key _centerKey = ValueKey('center');

  final Set<_AyahTileState> _visibleTiles = {};

  bool _onScrollEnd(ScrollEndNotification notification) {
    final viewport = context.findRenderObject()! as RenderBox;
    _AyahTileState? top;
    var topOffset = double.infinity;
    for (final tile in _visibleTiles) {
      final box = tile.context.findRenderObject();
      if (box is! RenderBox || !box.attached) continue;
      final bottom = box.localToGlobal(
        Offset(0, box.size.height),
        ancestor: viewport,
      );
      if (bottom.dy > 0 && bottom.dy < topOffset) {
        top = tile;
        topOffset = bottom.dy;
      }
    }
    if (top != null) widget.onPageReached(top.widget.ayah.page);
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final ayahs =
        ref.watch(surahAyahsProvider(widget.surahId)).value ?? const <Ayah>[];
    if (ayahs.isEmpty) return ColoredBox(color: widget.colors.background);
    final found = ayahs.indexWhere((ayah) => ayah.id == widget.startAyahId);
    final start = found < 0 ? 0 : found;

    Widget tile(int index) => _AyahTile(
      ayah: ayahs[index],
      reader: this,
      paragraph: AyahParagraph(
        ayahs: [ayahs[index]],
        style: AppTypography.quran(
          fontSize: widget.fontSize,
          color: widget.colors.ink,
        ),
        colors: widget.colors,
        highlightedAyahId: widget.highlightedAyahId,
        bookmarkTags: ref.watch(bookmarkTagsProvider),
        onAyahTap: widget.onAyahTap,
        onAyahLongPress: widget.onAyahLongPress,
      ),
    );
    final banner = SurahBanner(
      firstAyah: ayahs.first,
      colors: widget.colors,
      fontSize: widget.fontSize,
    );

    const padding = EdgeInsets.symmetric(horizontal: AppSpacing.lg);
    return ColoredBox(
      color: widget.colors.background,
      child: NotificationListener<ScrollEndNotification>(
        onNotification: _onScrollEnd,
        child: CustomScrollView(
          key: ValueKey((widget.surahId, widget.startAyahId)),
          controller: widget.controller,
          center: _centerKey,
          slivers: [
            // Upwards: the ayah before the start comes first, the banner last.
            SliverPadding(
              padding: padding,
              sliver: SliverList.builder(
                itemCount: start == 0 ? 0 : start + 1,
                itemBuilder: (_, index) =>
                    index == start ? banner : tile(start - 1 - index),
              ),
            ),
            SliverPadding(
              key: _centerKey,
              padding: padding,
              sliver: SliverList.list(
                children: [
                  if (start == 0)
                    banner
                  else
                    const SizedBox(height: AppSpacing.md),
                ],
              ),
            ),
            SliverPadding(
              padding: padding,
              sliver: SliverList.builder(
                itemCount: ayahs.length - start,
                itemBuilder: (_, index) => tile(start + index),
              ),
            ),
            SliverToBoxAdapter(
              child: _SurahNavigation(
                surahId: widget.surahId,
                onSelected: widget.onSurahSelected,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tells the reader which ayahs exist on screen right now.
class _AyahTile extends StatefulWidget {
  const _AyahTile({
    required this.ayah,
    required this.reader,
    required this.paragraph,
  });

  final Ayah ayah;
  final _SurahReaderState reader;
  final Widget paragraph;

  @override
  State<_AyahTile> createState() => _AyahTileState();
}

class _AyahTileState extends State<_AyahTile> {
  @override
  void initState() {
    super.initState();
    widget.reader._visibleTiles.add(this);
  }

  @override
  void dispose() {
    widget.reader._visibleTiles.remove(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
    child: widget.paragraph,
  );
}

class _SurahNavigation extends ConsumerWidget {
  const _SurahNavigation({required this.surahId, required this.onSelected});

  final int surahId;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final surahs = ref.watch(surahsProvider).value;
    final previous = surahs?[surahId - 1];
    final next = surahs?[surahId + 1];
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: previous == null
                ? const SizedBox.shrink()
                : OutlinedButton(
                    onPressed: () => onSelected(previous.id),
                    child: Text('السابقة: ${previous.nameAr}'),
                  ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Flexible(
            child: next == null
                ? const SizedBox.shrink()
                : OutlinedButton(
                    onPressed: () => onSelected(next.id),
                    child: Text('التالية: ${next.nameAr}'),
                  ),
          ),
        ],
      ),
    );
  }
}
