import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/constants/app_constants.dart';
import 'package:sakina/core/constants/mushaf_layout.dart';
import 'package:sakina/core/constants/quran_ref.dart';
import 'package:sakina/core/theme/app_tokens.dart';
import 'package:sakina/core/utils/arabic_digits.dart';
import 'package:sakina/features/quran/application/quran_providers.dart';
import 'package:sakina/features/quran/domain/quran_models.dart';
import 'package:sakina/shared/widgets/app_bottom_sheet.dart';
import 'package:sakina/shared/widgets/arabic_digits_formatter.dart';

/// Asks for the number of a page, juz or surah. Returns where to go.
Future<QuranTarget?> showQuickJump(BuildContext context) =>
    showAppBottomSheet<QuranTarget>(
      context,
      title: 'الانتقال السريع',
      builder: (_) => const _QuickJump(),
    );

enum _Unit {
  page('الصفحة', AppConstants.totalMushafPages),
  juz('الجزء', AppConstants.totalJuz),
  surah('السورة', AppConstants.totalSurahs);

  const _Unit(this.labelAr, this.last);

  final String labelAr;
  final int last;
}

class _QuickJump extends ConsumerStatefulWidget {
  const _QuickJump();

  @override
  ConsumerState<_QuickJump> createState() => _QuickJumpState();
}

class _QuickJumpState extends ConsumerState<_QuickJump> {
  final TextEditingController _input = TextEditingController();
  _Unit _unit = _Unit.page;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  int? get _number => parseArabicInt(_input.text);

  bool get _isValid => switch (_number) {
    null => false,
    final number => number >= 1 && number <= _unit.last,
  };

  QuranTarget? _target(Map<int, Surah>? surahs) {
    final number = _number;
    if (number == null || !_isValid) return null;
    return switch (_unit) {
      _Unit.page => QuranTarget(page: number),
      _Unit.juz => QuranTarget(page: MushafLayout.juzStartPage(number)),
      _Unit.surah => switch (surahs?[number]) {
        null => null,
        final surah => QuranTarget(
          page: surah.startPage,
          ayahId: ayahIdOf(surah.id, 1),
        ),
      },
    };
  }

  /// What the number means, before going there.
  String? _hint(Map<int, Surah>? surahs) {
    final target = _target(surahs);
    if (target == null) return null;
    return switch (_unit) {
      _Unit.page => null,
      _Unit.juz => 'يبدأ من صفحة ${target.page}',
      _Unit.surah => 'سورة ${surahs?[_number]?.nameAr}، صفحة ${target.page}',
    }?.toArabicDigits();
  }

  @override
  Widget build(BuildContext context) {
    final surahs = ref.watch(surahsProvider).value;
    final target = _target(surahs);
    final range = 'من 1 إلى ${_unit.last}'.toArabicDigits();
    void go() {
      if (target != null) Navigator.pop(context, target);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        Wrap(
          spacing: AppSpacing.sm,
          children: [
            for (final unit in _Unit.values)
              ChoiceChip(
                label: Text(unit.labelAr),
                showCheckmark: false,
                selected: unit == _unit,
                onSelected: (_) => setState(() => _unit = unit),
              ),
          ],
        ),
        TextField(
          controller: _input,
          autofocus: true,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.go,
          inputFormatters: [
            const ArabicDigitsFormatter(),
            LengthLimitingTextInputFormatter(3),
          ],
          decoration: InputDecoration(
            hintText: 'رقم ${_unit.labelAr}، $range',
            helperText: _hint(surahs) ?? ' ',
            errorText: _input.text.isEmpty || _isValid
                ? null
                : 'اكتب رقمًا $range',
          ),
          onChanged: (_) => setState(() {}),
          onSubmitted: (_) => go(),
        ),
        FilledButton(
          onPressed: target == null ? null : go,
          child: const Text('انتقال'),
        ),
      ],
    );
  }
}
