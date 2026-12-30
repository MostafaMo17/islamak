import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/constants/app_enums.dart';
import 'package:sakina/core/theme/app_tokens.dart';
import 'package:sakina/core/theme/bookmark_colors.dart';
import 'package:sakina/core/theme/mushaf_theme.dart';
import 'package:sakina/core/utils/ayah_mark.dart';
import 'package:sakina/features/quran/domain/quran_models.dart';

/// Ayahs flowing one after another, each of which can be tapped.
class AyahParagraph extends StatefulWidget {
  const AyahParagraph({
    required this.ayahs,
    required this.style,
    required this.colors,
    required this.highlightedAyahId,
    required this.onAyahTap,
    required this.onAyahLongPress,
    this.bookmarkTags = const {},
    super.key,
  });

  final List<Ayah> ayahs;
  final TextStyle style;
  final MushafThemeColors colors;
  final int? highlightedAyahId;
  final Map<int, BookmarkTag> bookmarkTags;
  final ValueChanged<Ayah> onAyahTap;
  final ValueChanged<Ayah> onAyahLongPress;

  @override
  State<AyahParagraph> createState() => _AyahParagraphState();
}

class _AyahParagraphState extends State<AyahParagraph> {
  final GlobalKey _textKey = GlobalKey();

  RenderParagraph? get _paragraph =>
      _textKey.currentContext?.findRenderObject() as RenderParagraph?;

  @override
  void initState() {
    super.initState();
    _showHighlight();
  }

  @override
  void didUpdateWidget(AyahParagraph oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.highlightedAyahId != widget.highlightedAyahId) {
      _showHighlight();
    }
  }

  static int _length(Ayah ayah) =>
      ayah.textUthmani.length + ayahMark(ayah.number).length + 2;

  Ayah _ayahAt(Offset globalPosition) {
    final paragraph = _paragraph!;
    final offset = paragraph
        .getPositionForOffset(paragraph.globalToLocal(globalPosition))
        .offset;
    var end = 0;
    for (final ayah in widget.ayahs) {
      end += _length(ayah);
      if (offset < end) return ayah;
    }
    return widget.ayahs.last;
  }

  /// Scrolls the highlighted ayah into view, if it is in this paragraph.
  void _showHighlight() {
    final index = widget.ayahs.indexWhere(
      (ayah) => ayah.id == widget.highlightedAyahId,
    );
    if (index < 0) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final paragraph = _paragraph;
      if (paragraph == null) return;
      final start = widget.ayahs
          .take(index)
          .fold(0, (length, ayah) => length + _length(ayah));
      final boxes = paragraph.getBoxesForSelection(
        TextSelection(
          baseOffset: start,
          extentOffset: start + widget.ayahs[index].textUthmani.length,
        ),
      );
      if (boxes.isEmpty) return;
      paragraph.showOnScreen(
        rect: boxes.first.toRect().inflate(AppSpacing.lg),
        duration: AppMotion.standard,
        curve: AppMotion.curve,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapUp: (details) => widget.onAyahTap(_ayahAt(details.globalPosition)),
      onLongPressStart: (details) =>
          widget.onAyahLongPress(_ayahAt(details.globalPosition)),
      child: RichText(
        key: _textKey,
        textAlign: TextAlign.justify,
        textScaler: MediaQuery.textScalerOf(context),
        text: TextSpan(
          style: widget.style,
          children: [
            for (final ayah in widget.ayahs)
              TextSpan(
                style: ayah.id == widget.highlightedAyahId
                    ? TextStyle(backgroundColor: widget.colors.highlight)
                    : null,
                children: [
                  TextSpan(text: '${ayah.textUthmani}\u00A0'),
                  TextSpan(
                    text: '${ayahMark(ayah.number)} ',
                    style: TextStyle(
                      color:
                          widget.bookmarkTags[ayah.id]?.color ??
                          widget.colors.marker,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
