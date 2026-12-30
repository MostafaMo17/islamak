import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/constants/app_enums.dart';
import 'package:sakina/core/theme/app_tokens.dart';
import 'package:sakina/features/quran/application/mushaf_settings_controller.dart';
import 'package:sakina/features/quran/presentation/reader/reader_toolbar.dart';
import 'package:sakina/shared/widgets/app_bottom_sheet.dart';
import 'package:sakina/shared/widgets/section_header.dart';

Future<void> showReaderSettings(BuildContext context) =>
    showAppBottomSheet<void>(
      context,
      title: 'إعدادات القراءة',
      builder: (_) => const _ReaderSettings(),
    );

class _ReaderSettings extends ConsumerWidget {
  const _ReaderSettings();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(mushafSettingsControllerProvider);
    final controller = ref.read(mushafSettingsControllerProvider.notifier);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        const SectionHeader('طريقة العرض'),
        SegmentedButton<MushafReadingMode>(
          showSelectedIcon: false,
          segments: [
            for (final mode in MushafReadingMode.values)
              ButtonSegment(value: mode, label: Text(mode.labelAr)),
          ],
          selected: {settings.readingMode},
          onSelectionChanged: (selection) =>
              controller.setReadingMode(selection.single),
        ),
        const SectionHeader('لون الصفحة'),
        SegmentedButton<MushafReadingTheme>(
          showSelectedIcon: false,
          segments: [
            for (final theme in MushafReadingTheme.values)
              ButtonSegment(value: theme, label: Text(theme.labelAr)),
          ],
          selected: {settings.readingTheme},
          onSelectionChanged: (selection) =>
              controller.setReadingTheme(selection.single),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('أسطر المصحف المطبوع'),
          subtitle: const Text('صفحة كاملة على الشاشة، كما في مصحف المدينة.'),
          value: settings.printedPages,
          onChanged: controller.setPrintedPages,
        ),
        const SectionHeader('حجم الخط'),
        Slider(
          value: settings.fontSize.clamp(18, 44),
          min: 18,
          max: 44,
          divisions: 13,
          onChanged: (size) {
            controller.setFontSize(size);
            // A printed page has one fixed size.
            if (settings.printedPages &&
                settings.readingMode == MushafReadingMode.page) {
              controller.setPrintedPages(false);
            }
          },
        ),
        const SectionHeader('سرعة التمرير التلقائي'),
        SegmentedButton<int>(
          showSelectedIcon: false,
          segments: [
            for (final (index, label) in AutoScrollControls.speedLabels.indexed)
              ButtonSegment(value: index, label: Text(label)),
          ],
          selected: {settings.autoScrollSpeedIdx.clamp(0, 2)},
          onSelectionChanged: (selection) =>
              controller.setAutoScrollSpeedIdx(selection.single),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('إبقاء الشاشة مضاءة'),
          value: settings.keepScreenOn,
          onChanged: controller.setKeepScreenOn,
        ),
      ],
    );
  }
}
