import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/error/result.dart';
import 'package:sakina/core/services/text_file_service.dart';
import 'package:sakina/core/theme/app_tokens.dart';
import 'package:sakina/core/utils/arabic_digits.dart';
import 'package:sakina/features/quran/application/quran_library_controller.dart';
import 'package:sakina/shared/widgets/app_bottom_sheet.dart';

/// Imports a Quran or tafsir file without rebuilding the app.
Future<void> showQuranImport(BuildContext context) => showAppBottomSheet<void>(
  context,
  title: 'استيراد المصحف أو التفسير',
  builder: (_) => const _QuranImportForm(),
);

class _QuranImportForm extends ConsumerStatefulWidget {
  const _QuranImportForm();

  @override
  ConsumerState<_QuranImportForm> createState() => _QuranImportFormState();
}

class _QuranImportFormState extends ConsumerState<_QuranImportForm> {
  bool _isImporting = false;
  String? _message;

  Future<void> _fromFile() async {
    final file = await ref.read(textFileServiceProvider).openJson();
    switch (file) {
      case Ok(value: final json?):
        await _import(json);
      case Ok():
        break;
      case Err():
        _finish('تعذّر فتح الملف.');
    }
  }

  Future<void> _fromClipboard() async {
    final json = (await Clipboard.getData(Clipboard.kTextPlain))?.text;
    json == null || json.trim().isEmpty
        ? _finish('الحافظة فارغة.')
        : await _import(json);
  }

  Future<void> _import(String json) async {
    if (!mounted) return;
    setState(() {
      _isImporting = true;
      _message = null;
    });
    final result = await ref
        .read(quranLibraryProvider.notifier)
        .importSource(json);
    _finish(
      switch (result) {
        Ok(value: (:final count, isTafsir: true)) => 'استورد تفسير $count آية.',
        Ok(value: (:final count, isTafsir: false)) => 'استوردت $count آية.',
        Err(:final failure) =>
          'الملف غير صالح (${failure.message}). لم يتغير شيء.',
      }.toArabicDigits(),
    );
  }

  void _finish(String message) {
    if (!mounted) return;
    setState(() {
      _isImporting = false;
      _message = message;
    });
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final message = _message;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        Text(
          'اختر ملف JSON بالصيغة الموضحة في DATA_SCHEMA.md، من مصدر موثّق مثل '
          'مجمع الملك فهد أو تنزيل. يُستبدل النص الحالي، وتبقى علاماتك.',
          style: text.bodySmall,
        ),
        FilledButton(
          onPressed: _isImporting ? null : _fromFile,
          child: const Text('اختيار ملف'),
        ),
        OutlinedButton(
          onPressed: _isImporting ? null : _fromClipboard,
          child: const Text('لصق من الحافظة'),
        ),
        if (_isImporting)
          Text(
            'جارٍ الاستيراد…',
            textAlign: TextAlign.center,
            style: text.bodyMedium,
          )
        else if (message != null)
          Text(message, textAlign: TextAlign.center, style: text.bodyMedium),
      ],
    );
  }
}
