import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/constants/app_constants.dart';
import 'package:sakina/core/constants/mushaf_layout.dart';
import 'package:sakina/core/theme/app_tokens.dart';
import 'package:sakina/core/utils/arabic_digits.dart';
import 'package:sakina/features/khatmah/application/khatmah_controller.dart';
import 'package:sakina/shared/widgets/app_bottom_sheet.dart';
import 'package:sakina/shared/widgets/section_header.dart';

Future<void> showNewKhatmahSheet(BuildContext context) =>
    showAppBottomSheet<void>(
      context,
      title: 'ختمة جديدة',
      builder: (_) => const _NewKhatmahForm(),
    );

class _NewKhatmahForm extends ConsumerStatefulWidget {
  const _NewKhatmahForm();

  @override
  ConsumerState<_NewKhatmahForm> createState() => _NewKhatmahFormState();
}

class _NewKhatmahFormState extends ConsumerState<_NewKhatmahForm> {
  static const List<int> _presets = [7, 15, 30, 60];

  final TextEditingController _title = TextEditingController();
  final TextEditingController _customDays = TextEditingController();
  int? _preset = 30;
  int _startJuz = 1;

  /// `null` while a custom number is missing.
  int? get _days => _preset ?? int.tryParse(_customDays.text);

  int get _pages =>
      MushafLayout.lastPage - MushafLayout.juzStartPage(_startJuz) + 1;

  bool get _isValid {
    final days = _days;
    return days != null && days >= 1 && days <= _pages;
  }

  @override
  void dispose() {
    _title.dispose();
    _customDays.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    final title = _title.text.trim();
    await ref
        .read(khatmahControllerProvider.notifier)
        .start(
          title: title.isEmpty ? 'ختمة القرآن' : title,
          targetDays: _days!,
          startJuz: _startJuz,
        );
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        TextField(
          controller: _title,
          maxLength: 40,
          decoration: const InputDecoration(
            hintText: 'اسم الختمة (اختياري)',
            counterText: '',
          ),
        ),
        const SectionHeader('مدة الختمة بالأيام'),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final days in _presets)
              ChoiceChip(
                label: Text('$days'.toArabicDigits()),
                showCheckmark: false,
                selected: _preset == days,
                onSelected: (_) => setState(() => _preset = days),
              ),
            ChoiceChip(
              label: const Text('مدة أخرى'),
              showCheckmark: false,
              selected: _preset == null,
              onSelected: (_) => setState(() => _preset = null),
            ),
          ],
        ),
        if (_preset == null)
          TextField(
            controller: _customDays,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(3),
            ],
            decoration: const InputDecoration(hintText: 'عدد الأيام'),
            onChanged: (_) => setState(() {}),
          ),
        const SectionHeader('ابدأ من الجزء'),
        DropdownButtonFormField<int>(
          initialValue: _startJuz,
          borderRadius: BorderRadius.circular(AppRadius.field),
          items: [
            for (var juz = 1; juz <= AppConstants.totalJuz; juz++)
              DropdownMenuItem(
                value: juz,
                child: Text('الجزء $juz'.toArabicDigits()),
              ),
          ],
          onChanged: (juz) => setState(() => _startJuz = juz!),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          _isValid
              ? 'نحو ${(_pages / _days!).ceil()} صفحة كل يوم'.toArabicDigits()
              : 'اكتب عدد أيام من 1 إلى $_pages'.toArabicDigits(),
          style: theme.textTheme.titleSmall,
          textAlign: TextAlign.center,
        ),
        FilledButton(
          onPressed: _isValid ? _start : null,
          child: const Text('ابدأ الختمة'),
        ),
      ],
    );
  }
}
