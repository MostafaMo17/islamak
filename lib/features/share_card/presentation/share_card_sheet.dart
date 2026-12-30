import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/theme/app_tokens.dart';
import 'package:sakina/core/theme/share_card_theme.dart';
import 'package:sakina/features/share_card/application/card_export_service.dart';
import 'package:sakina/features/share_card/domain/share_card_content.dart';
import 'package:sakina/features/share_card/presentation/widgets/share_card.dart';
import 'package:sakina/shared/widgets/app_bottom_sheet.dart';

/// Preview of the image, its colours, and the button that shares it.
Future<void> showShareCard(BuildContext context, ShareCardContent content) =>
    showAppBottomSheet<void>(
      context,
      title: 'مشاركة كبطاقة',
      builder: (_) => _ShareCardForm(content),
    );

class _ShareCardForm extends ConsumerStatefulWidget {
  const _ShareCardForm(this.content);

  final ShareCardContent content;

  @override
  ConsumerState<_ShareCardForm> createState() => _ShareCardFormState();
}

class _ShareCardFormState extends ConsumerState<_ShareCardForm> {
  final GlobalKey _cardKey = GlobalKey();
  ShareCardTheme _theme = ShareCardTheme.lapis;
  bool _showDedication = true;
  bool _isExporting = false;
  bool _hasFailed = false;

  Future<void> _export() async {
    final card =
        _cardKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    setState(() {
      _isExporting = true;
      _hasFailed = false;
    });
    final result = await ref.read(cardExportServiceProvider).export(card);
    if (!mounted) return;
    setState(() {
      _isExporting = false;
      _hasFailed = !result.isOk;
    });
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 380),
          child: FittedBox(
            child: RepaintBoundary(
              key: _cardKey,
              child: ShareCard(
                content: widget.content,
                theme: _theme,
                showDedication: _showDedication,
              ),
            ),
          ),
        ),
        SegmentedButton<ShareCardTheme>(
          showSelectedIcon: false,
          segments: [
            for (final theme in ShareCardTheme.values)
              ButtonSegment(value: theme, label: Text(theme.labelAr)),
          ],
          selected: {_theme},
          onSelectionChanged: (selection) =>
              setState(() => _theme = selection.single),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('إضافة سطر الصدقة الجارية'),
          value: _showDedication,
          onChanged: (value) => setState(() => _showDedication = value),
        ),
        if (_hasFailed)
          Text(
            'تعذّرت مشاركة الصورة. حاول مرة أخرى.',
            style: textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        FilledButton.icon(
          onPressed: _isExporting ? null : _export,
          icon: const Icon(Icons.ios_share_outlined, size: 18),
          label: const Text('مشاركة الصورة'),
        ),
      ],
    );
  }
}
