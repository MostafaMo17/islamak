import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/theme/app_tokens.dart';
import 'package:sakina/core/theme/mushaf_theme.dart';
import 'package:sakina/features/quran/application/quran_providers.dart';
import 'package:sakina/features/quran/domain/quran_models.dart';

/// Ayahs flowing one after another. Pressing long on an ayah, or tapping its
/// number, selects it; a plain tap is left to the page around it.
class AyahParagraph extends StatefulWidget {
  const AyahParagraph({
    required this.ayahs,
    required this.style,
    required this.colors,
    required this.highlightedAyahId,
    required this.onAyahSelected,
    super.key,
  });

  final List<Ayah> ayahs;
  final TextStyle style;
  final MushafThemeColors colors;
  final int? highlightedAyahId;
  final ValueChanged<Ayah> onAyahSelected;

  @override
  State<AyahParagraph> createState() => _AyahParagraphState();
}

class _AyahParagraphState extends State<AyahParagraph> {
  final GlobalKey _textKey = GlobalKey();
  final Map<int, (LongPressGestureRecognizer, TapGestureRecognizer)>
  _recognizers = {};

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

  @override
  void dispose() {
    for (final (longPress, tap) in _recognizers.values) {
      longPress.dispose();
      tap.dispose();
    }
    super.dispose();
  }

  (LongPressGestureRecognizer, TapGestureRecognizer) _recognizersFor(
    Ayah ayah,
  ) => _recognizers.putIfAbsent(
    ayah.id,
    () => (
      LongPressGestureRecognizer()
        ..onLongPress = () => widget.onAyahSelected(ayah),
      TapGestureRecognizer()..onTap = () => widget.onAyahSelected(ayah),
    ),
  );

  /// Scrolls the highlighted ayah into view, if it is in this paragraph.
  void _showHighlight() {
    final index = widget.ayahs.indexWhere(
      (ayah) => ayah.id == widget.highlightedAyahId,
    );
    if (index < 0) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final paragraph = _textKey.currentContext?.findRenderObject();
      if (paragraph is! RenderParagraph) return;
      final start = widget.ayahs
          .take(index)
          .fold(0, (length, ayah) => length + _plainText(ayah).length);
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

  static String _plainText(Ayah ayah) => '${ayah.textWithNumber} ';

  @override
  Widget build(BuildContext context) {
    return RichText(
      key: _textKey,
      textAlign: TextAlign.justify,
      textScaler: MediaQuery.textScalerOf(context),
      text: TextSpan(
        style: widget.style,
        children: [
          for (final ayah in widget.ayahs)
            TextSpan(
              style: ayah.id == widget.highlightedAyahId
                  ? TextStyle(
                      backgroundColor: widget.colors.marker.withValues(
                        alpha: 0.22,
                      ),
                    )
                  : null,
              children: [
                TextSpan(
                  text: '${ayah.textUthmani} ',
                  recognizer: _recognizersFor(ayah).$1,
                ),
                TextSpan(
                  text: '${ayah.marker} ',
                  style: TextStyle(color: widget.colors.marker),
                  recognizer: _recognizersFor(ayah).$2,
                ),
              ],
            ),
        ],
      ),
    );
  }
}
