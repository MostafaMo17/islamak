import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/theme/app_tokens.dart';
import 'package:sakina/core/theme/app_typography.dart';
import 'package:sakina/core/theme/mushaf_theme.dart';
import 'package:sakina/core/utils/arabic_digits.dart';
import 'package:sakina/features/quran/application/quran_providers.dart';
import 'package:sakina/features/quran/domain/quran_models.dart';
import 'package:sakina/features/quran/presentation/reader/ayah_paragraph.dart';
import 'package:sakina/features/quran/presentation/reader/surah_banner.dart';
import 'package:sakina/shared/widgets/subtle_geometric_backdrop.dart';

/// One framed page of the Mushaf. Scrolls when the text is larger than it.
class MushafPage extends ConsumerWidget {
  const MushafPage({
    required this.page,
    required this.controller,
    required this.colors,
    required this.fontSize,
    required this.highlightedAyahId,
    required this.onAyahSelected,
    super.key,
  });

  final int page;
  final ScrollController controller;
  final MushafThemeColors colors;
  final double fontSize;
  final int? highlightedAyahId;
  final ValueChanged<Ayah> onAyahSelected;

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
    final ayahs = ref.watch(pageAyahsProvider(page)).value ?? const <Ayah>[];
    final surahs = ref.watch(surahsProvider).value;
    final small = Theme.of(context).textTheme.labelSmall!
        .copyWith(color: colors.ink);
    final first = ayahs.firstOrNull;
    return ColoredBox(
      color: colors.background,
      child: CustomPaint(
        painter: _FramePainter(colors.marker),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: first == null
                    ? const []
                    : [
                        Flexible(
                          child: Text(
                            'سورة ${surahs?[first.surahId]?.nameAr ?? ''}',
                            style: small,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Text(
                          'الجزء ${first.juz}، الحزب ${first.hizb}'
                              .toArabicDigits(),
                          style: small,
                        ),
                      ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Expanded(
                child: SingleChildScrollView(
                  controller: controller,
                  // Lets the last line scroll clear of the floating button.
                  padding: const EdgeInsets.only(bottom: AppSpacing.xl),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final group in _bySurah(ayahs)) ...[
                        if (group.first.number == 1)
                          SurahBanner(
                            firstAyah: group.first,
                            colors: colors,
                            fontSize: fontSize,
                          ),
                        AyahParagraph(
                          ayahs: group,
                          style: AppTypography.quran(
                            fontSize: fontSize,
                            color: colors.ink,
                          ),
                          colors: colors,
                          highlightedAyahId: highlightedAyahId,
                          onAyahSelected: onAyahSelected,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text('$page'.toArabicDigits(), style: small),
            ],
          ),
        ),
      ),
    );
  }
}

/// A double gold border with a small star in every corner.
class _FramePainter extends CustomPainter {
  const _FramePainter(this.gold);

  final Color gold;

  @override
  void paint(Canvas canvas, Size size) {
    final outer = (Offset.zero & size).deflate(10);
    final inner = outer.deflate(4);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..color = gold.withValues(alpha: 0.7);
    canvas
      ..drawRect(outer, line..strokeWidth = 1.5)
      ..drawRect(inner, line..strokeWidth = 0.5);
    final star = Paint()..color = gold;
    for (final corner in [
      outer.topLeft,
      outer.topRight,
      outer.bottomLeft,
      outer.bottomRight,
    ]) {
      canvas.drawPath(eightPointStar(corner, 6), star);
    }
  }

  @override
  bool shouldRepaint(_FramePainter oldDelegate) => oldDelegate.gold != gold;
}
