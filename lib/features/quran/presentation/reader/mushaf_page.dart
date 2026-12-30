import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/theme/app_tokens.dart';
import 'package:sakina/core/theme/app_typography.dart';
import 'package:sakina/core/theme/mushaf_theme.dart';
import 'package:sakina/core/utils/arabic_digits.dart';
import 'package:sakina/features/quran/application/quran_providers.dart';
import 'package:sakina/features/quran/domain/printed_page.dart';
import 'package:sakina/features/quran/domain/quran_models.dart';
import 'package:sakina/features/quran/presentation/reader/ayah_paragraph.dart';
import 'package:sakina/features/quran/presentation/reader/mushaf_ornaments.dart';
import 'package:sakina/features/quran/presentation/reader/printed_text.dart';
import 'package:sakina/features/quran/presentation/reader/surah_banner.dart';

/// One framed page of the Mushaf: surah and juz above, the page number in a
/// medallion on the lower border.
class MushafPage extends ConsumerWidget {
  const MushafPage({
    required this.page,
    required this.controller,
    required this.colors,
    required this.isPrinted,
    required this.fontSize,
    required this.highlightedAyahId,
    required this.onAyahTap,
    required this.onAyahLongPress,
    super.key,
  });

  final int page;
  final ScrollController controller;
  final MushafThemeColors colors;

  /// The lines of the printed Mushaf instead of flowing text in [fontSize].
  final bool isPrinted;
  final double fontSize;
  final int? highlightedAyahId;
  final ValueChanged<Ayah> onAyahTap;
  final ValueChanged<Ayah> onAyahLongPress;

  static const double _medallionHeight = 24;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ayahs = ref.watch(pageAyahsProvider(page)).value ?? const <Ayah>[];
    final surahs = ref.watch(surahsProvider).value;
    final small = Theme.of(context).textTheme.labelSmall!
        .copyWith(color: colors.ink.withValues(alpha: 0.75), height: 1.3);
    final first = ayahs.firstOrNull;
    final lines = isPrinted ? printedLinesOf(ayahs) : null;
    return ColoredBox(
      color: colors.background,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xs),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      first == null
                          ? ''
                          : 'سورة ${surahs?[first.surahId]?.nameAr ?? ''}',
                      style: small,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    first == null
                        ? ''
                        : 'الجزء ${first.juz}، الحزب ${first.hizb}'
                              .toArabicDigits(),
                    style: small,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Expanded(
              child: Stack(
                alignment: Alignment.bottomCenter,
                children: [
                  Positioned.fill(
                    bottom: _medallionHeight / 2,
                    child: RepaintBoundary(
                      child: CustomPaint(
                        painter: MushafFramePainter(
                          gold: colors.marker,
                          paper: colors.background,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(
                            MushafFramePainter.thickness + 4,
                            MushafFramePainter.thickness + 2,
                            MushafFramePainter.thickness + 4,
                            MushafFramePainter.thickness + 4,
                          ),
                          child: lines == null
                              ? _FlowingText(page: this, ayahs: ayahs)
                              : PrintedText(
                                  lines: lines,
                                  controller: controller,
                                  colors: colors,
                                  highlightedAyahId: highlightedAyahId,
                                  onAyahTap: onAyahTap,
                                  onAyahLongPress: onAyahLongPress,
                                ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    height: _medallionHeight,
                    child: DecoratedBox(
                      decoration: ShapeDecoration(
                        color: colors.background,
                        shape: StadiumBorder(
                          side: BorderSide(color: colors.marker),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                        ),
                        child: Center(
                          widthFactor: 1,
                          child: MediaQuery.withNoTextScaling(
                            child: Text(
                              '$page'.toArabicDigits(),
                              style: small.copyWith(color: colors.ink),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The page as running text in the size the reader chose. Scrolls when it is
/// larger than the page.
class _FlowingText extends ConsumerWidget {
  const _FlowingText({required this.page, required this.ayahs});

  final MushafPage page;
  final List<Ayah> ayahs;

  /// Splits a page into runs of ayahs of the same surah.
  static List<List<Ayah>> _bySurah(List<Ayah> ayahs) {
    final groups = <List<Ayah>>[];
    for (final ayah in ayahs) {
      if (groups.isEmpty || groups.last.first.surahId != ayah.surahId) {
        groups.add([]);
      }
      groups.last.add(ayah);
    }
    return groups;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tags = ref.watch(bookmarkTagsProvider);
    return SingleChildScrollView(
      controller: page.controller,
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final group in _bySurah(ayahs)) ...[
            if (group.first.number == 1)
              SurahBanner(
                firstAyah: group.first,
                colors: page.colors,
                fontSize: page.fontSize,
              ),
            AyahParagraph(
              ayahs: group,
              style: AppTypography.quran(
                fontSize: page.fontSize,
                color: page.colors.ink,
              ),
              colors: page.colors,
              highlightedAyahId: page.highlightedAyahId,
              bookmarkTags: tags,
              onAyahTap: page.onAyahTap,
              onAyahLongPress: page.onAyahLongPress,
            ),
          ],
        ],
      ),
    );
  }
}
