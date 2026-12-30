import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/constants/app_constants.dart';
import 'package:sakina/core/constants/app_enums.dart';
import 'package:sakina/core/services/haptics_service.dart';
import 'package:sakina/core/theme/app_tokens.dart';
import 'package:sakina/core/theme/app_typography.dart';
import 'package:sakina/core/utils/arabic_digits.dart';
import 'package:sakina/core/utils/clock.dart';
import 'package:sakina/core/utils/hijri_formatter.dart';
import 'package:sakina/core/utils/time_formatter.dart';
import 'package:sakina/features/prayer_times/application/prayer_settings_controller.dart';
import 'package:sakina/features/prayer_times/application/prayer_times_providers.dart';
import 'package:sakina/shared/widgets/app_bottom_sheet.dart';
import 'package:sakina/shared/widgets/section_header.dart';

Future<void> showPrayerSettings(BuildContext context) =>
    showAppBottomSheet<void>(
      context,
      title: 'إعدادات المواقيت',
      builder: (_) => const _PrayerSettingsForm(),
    );

class _PrayerSettingsForm extends ConsumerWidget {
  const _PrayerSettingsForm();

  static const List<CalcMethod> _methods = [
    CalcMethod.egyptian,
    CalcMethod.ummAlQura,
    CalcMethod.muslimWorldLeague,
    CalcMethod.karachi,
    CalcMethod.dubai,
    CalcMethod.qatar,
    CalcMethod.kuwait,
    CalcMethod.moonsightingCommittee,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(prayerSettingsControllerProvider);
    final controller = ref.read(prayerSettingsControllerProvider.notifier);
    final now = ref.watch(clockProvider)();
    final moment = ref.watch(prayerCalendarProvider).value?.momentAt(now);
    final hasOffsets =
        settings.hijriOffsetDays != 0 ||
        settings.adjustments.values.any((minutes) => minutes != 0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        const SectionHeader('طريقة الحساب'),
        DropdownButtonFormField<CalcMethod>(
          // A new city can change the method while this field exists.
          key: ValueKey(settings.calcMethod),
          initialValue: settings.calcMethod,
          isExpanded: true,
          borderRadius: BorderRadius.circular(AppRadius.field),
          items: [
            for (final method in {..._methods, settings.calcMethod})
              DropdownMenuItem(
                value: method,
                child: Text(method.labelAr, overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: (method) => controller.setCalcMethod(method!),
        ),
        const SectionHeader('وقت العصر على مذهب'),
        SegmentedButton<AsrMadhab>(
          showSelectedIcon: false,
          segments: [
            for (final madhab in AsrMadhab.values)
              ButtonSegment(value: madhab, label: Text(madhab.labelAr)),
          ],
          selected: {settings.madhab},
          onSelectionChanged: (selection) =>
              controller.setMadhab(selection.single),
        ),
        const SectionHeader('تعديل المواقيت بالدقائق'),
        for (final slot in PrayerSlot.values)
          _Stepper(
            label: slot.labelAr,
            detail: moment == null
                ? null
                : TimeFormatter.time12h(moment.today[slot]),
            value: settings.adjustments[slot]!,
            limit: AppConstants.maxPrayerAdjustmentMinutes,
            onChanged: (minutes) => controller.setAdjustment(slot, minutes),
          ),
        const SectionHeader('تعديل التاريخ الهجري بالأيام'),
        _Stepper(
          label: 'التاريخ الهجري',
          detail: HijriFormatter.format(
            moment?.localNow ?? now,
            offsetDays: settings.hijriOffsetDays,
          ),
          value: settings.hijriOffsetDays,
          limit: AppConstants.maxHijriOffsetDays,
          onChanged: controller.setHijriOffsetDays,
        ),
        OutlinedButton(
          onPressed: hasOffsets ? controller.resetOffsets : null,
          child: const Text('إعادة ضبط التعديلات'),
        ),
      ],
    );
  }
}

/// `label  −  value  +`, from `-limit` to `limit`.
class _Stepper extends ConsumerWidget {
  const _Stepper({
    required this.label,
    required this.detail,
    required this.value,
    required this.limit,
    required this.onChanged,
  });

  final String label;

  /// What the current value leads to: the resulting time or date.
  final String? detail;
  final int value;
  final int limit;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final detail = this.detail;

    void change(int by) {
      ref.read(hapticsServiceProvider).selection();
      onChanged(value + by);
    }

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: theme.textTheme.titleSmall),
              if (detail != null)
                Text(
                  detail,
                  style: AppTypography.tabular(theme.textTheme.bodySmall!),
                ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'إنقاص $label',
          icon: const Icon(Icons.remove),
          onPressed: value > -limit ? () => change(-1) : null,
        ),
        SizedBox(
          width: 44,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              signedArabic(value),
              style: AppTypography.tabular(theme.textTheme.titleMedium!),
            ),
          ),
        ),
        IconButton(
          tooltip: 'زيادة $label',
          icon: const Icon(Icons.add),
          onPressed: value < limit ? () => change(1) : null,
        ),
      ],
    );
  }
}
