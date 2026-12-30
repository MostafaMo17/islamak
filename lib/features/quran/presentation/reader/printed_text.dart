import 'dart:math';

import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/constants/app_enums.dart';
import 'package:sakina/core/theme/app_typography.dart';
import 'package:sakina/core/theme/bookmark_colors.dart';
import 'package:sakina/core/theme/mushaf_theme.dart';
import 'package:sakina/core/utils/ayah_mark.dart';
import 'package:sakina/features/quran/application/quran_providers.dart';
import 'package:sakina/features/quran/domain/printed_page.dart';
import 'package:sakina/features/quran/domain/quran_models.dart';
import 'package:sakina/features/quran/presentation/reader/surah_banner.dart';

/// The text of one page with the lines of the printed Mushaf, as large as the
/// space allows. Scrolls only where that would be too small to read.
class PrintedText extends ConsumerWidget {
  const PrintedText({
    required this.lines,
    required this.controller,
    required this.colors,
    required this.highlightedAyahId,
    required this.onAyahTap,
    required this.onAyahLongPress,
    super.key,
  });

  /// Width of a line in font sizes. Most lines need 13 to 18: shorter ones get
  /// wider spaces, longer ones are condensed a little.
  static const double _lineWidth = 17.2;

  /// The first two pages have short, centred lines.
  static const double _openingLineWidth = 15.6;

  /// Lowest and highest line height in font sizes.
  static const double _minLeading = 1.62;
  static const double _maxLeading = 2.35;
  static const double _minFontSize = 15;

  final List<PrintedLine> lines;
  final ScrollController controller;
  final MushafThemeColors colors;
  final int? highlightedAyahId;
  final ValueChanged<Ayah> onAyahTap;
  final ValueChanged<Ayah> onAyahLongPress;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final basmala = ref.watch(basmalaProvider).value ?? '';
    final tags = ref.watch(bookmarkTagsProvider);
    return LayoutBuilder(
      builder: (context, constraints) {
        final isOpening = lines.length < 15;
        final widthInEms = isOpening ? _openingLineWidth : _lineWidth;
        final widest = constraints.maxWidth / widthInEms;
        final space = constraints.maxHeight / lines.length;
        // On a short screen the whole page gets smaller, like a small print.
        final fitted = min(widest, space / _minLeading);
        final doesFit = fitted >= _minFontSize;
        final fontSize = doesFit ? fitted : max(widest, _minFontSize);
        final lineHeight = doesFit
            ? min(space, fontSize * _maxLeading)
            : fontSize * 1.9;
        final width = min(constraints.maxWidth, fontSize * widthInEms);
        final style = AppTypography.quran(
          fontSize: fontSize,
          color: colors.ink,
        ).copyWith(height: 1.6);

        return SingleChildScrollView(
          controller: controller,
          physics: doesFit ? const NeverScrollableScrollPhysics() : null,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (final line in lines)
                  SizedBox(
                    width: width,
                    height: lineHeight,
                    child: switch (line) {
                      SurahTitleLine(:final firstAyah) => Center(
                        child: SurahTitle(
                          surahId: firstAyah.surahId,
                          colors: colors,
                          height: min(lineHeight * 0.92, fontSize * 2.3),
                        ),
                      ),
                      BasmalaLine() => _Line(
                        spans: [TextSpan(text: basmala)],
                        style: style,
                        width: width,
                        isCentered: true,
                      ),
                      TextLine(:final parts) => _TappableLine(
                        parts: parts,
                        onTap: onAyahTap,
                        onLongPress: onAyahLongPress,
                        child: _Line(
                          spans: _spans(parts, tags),
                          style: style,
                          width: width,
                          isCentered: isOpening,
                        ),
                      ),
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  List<TextSpan> _spans(List<LinePart> parts, Map<int, BookmarkTag> tags) => [
    for (final (index, part) in parts.indexed)
      TextSpan(
        style: part.ayah.id == highlightedAyahId
            ? TextStyle(backgroundColor: colors.highlight)
            : null,
        children: [
          TextSpan(text: part.text),
          if (part.isEnd) ...[
            // Never apart from the last word.
            const TextSpan(text: '\u00A0'),
            _mark(part.ayah, tags),
          ],
          if (index < parts.length - 1) const TextSpan(text: ' '),
        ],
      ),
  ];

  TextSpan _mark(Ayah ayah, Map<int, BookmarkTag> tags) => TextSpan(
    text: ayahMark(ayah.number),
    style: TextStyle(color: tags[ayah.id]?.color ?? colors.marker),
  );
}

/// One line, stretched or condensed to exactly [width].
class _Line extends StatelessWidget {
  const _Line({
    required this.spans,
    required this.style,
    required this.width,
    required this.isCentered,
  });

  final List<TextSpan> spans;
  final TextStyle style;
  final double width;
  final bool isCentered;

  double _measure(double wordSpacing) {
    final painter = TextPainter(
      text: TextSpan(
        style: style.copyWith(wordSpacing: wordSpacing),
        children: spans,
      ),
      textDirection: TextDirection.rtl,
      maxLines: 1,
    )..layout();
    final result = painter.width;
    painter.dispose();
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final natural = _measure(0);
    var wordSpacing = 0.0;
    var scale = 1.0;
    // The short last line of a surah stands in the middle, like in print.
    final isShort = natural < width * 0.6;
    if (natural > width) {
      scale = width / natural;
    } else if (!isCentered && !isShort) {
      final spaces = _measure(1) - natural;
      if (spaces > 0) wordSpacing = (width - natural) / spaces;
    }
    return OverflowBox(
      minWidth: 0,
      minHeight: 0,
      maxWidth: double.infinity,
      maxHeight: double.infinity,
      child: Transform.scale(
        scaleX: scale,
        child: RichText(
          softWrap: false,
          // Not for its looks: with any other alignment Flutter lays the text
          // out again at its exact width, and rounding can then wrap it.
          textAlign: TextAlign.left,
          text: TextSpan(
            style: style.copyWith(wordSpacing: wordSpacing),
            children: spans,
          ),
        ),
      ),
    );
  }
}

/// Finds the ayah under the finger.
class _TappableLine extends StatelessWidget {
  const _TappableLine({
    required this.parts,
    required this.onTap,
    required this.onLongPress,
    required this.child,
  });

  final List<LinePart> parts;
  final ValueChanged<Ayah> onTap;
  final ValueChanged<Ayah> onLongPress;
  final Widget child;

  Ayah _ayahAt(BuildContext context, Offset globalPosition) {
    RenderParagraph? paragraph;
    void visit(RenderObject object) {
      if (object is RenderParagraph) {
        paragraph = object;
      } else {
        object.visitChildren(visit);
      }
    }

    context.findRenderObject()!.visitChildren(visit);
    final offset = paragraph!
        .getPositionForOffset(paragraph!.globalToLocal(globalPosition))
        .offset;
    var end = 0;
    for (final part in parts) {
      end += part.text.length + 1;
      if (part.isEnd) end += ayahMark(part.ayah.number).length + 1;
      if (offset < end) return part.ayah;
    }
    return parts.last.ayah;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapUp: (details) => onTap(_ayahAt(context, details.globalPosition)),
      onLongPressStart: (details) =>
          onLongPress(_ayahAt(context, details.globalPosition)),
      child: child,
    );
  }
}
