import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/constants/app_enums.dart';
import 'package:sakina/core/theme/app_tokens.dart';
import 'package:sakina/core/theme/mushaf_theme.dart';
import 'package:sakina/features/quran/application/mushaf_settings_controller.dart';

/// The pill below the page with everything a reader changes often.
class ReaderToolbar extends ConsumerWidget {
  const ReaderToolbar({
    required this.colors,
    required this.onOpenIndex,
    required this.onQuickJump,
    required this.onToggleAutoScroll,
    required this.onFullScreen,
    super.key,
  });

  final MushafThemeColors colors;
  final VoidCallback onOpenIndex;
  final VoidCallback onQuickJump;
  final VoidCallback onToggleAutoScroll;
  final VoidCallback onFullScreen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(mushafSettingsControllerProvider);
    final controller = ref.read(mushafSettingsControllerProvider.notifier);
    final isPageMode = settings.readingMode == MushafReadingMode.page;
    const themes = MushafReadingTheme.values;
    final nextTheme = themes[(settings.readingTheme.index + 1) % themes.length];
    return ReaderPill(
      colors: colors,
      children: [
        IconButton(
          tooltip: 'الفهرس والبحث',
          icon: const Icon(Icons.manage_search_outlined),
          onPressed: onOpenIndex,
        ),
        IconButton(
          tooltip: 'الانتقال السريع',
          icon: const Icon(Icons.pin_outlined),
          onPressed: onQuickJump,
        ),
        IconButton(
          tooltip: isPageMode ? 'وضع السورة' : 'وضع الصفحات',
          icon: Icon(
            isPageMode
                ? Icons.view_agenda_outlined
                : Icons.auto_stories_outlined,
          ),
          onPressed: () => controller.setReadingMode(
            isPageMode ? MushafReadingMode.surah : MushafReadingMode.page,
          ),
        ),
        IconButton(
          tooltip: 'لون الصفحة: ${nextTheme.labelAr}',
          icon: const Icon(Icons.palette_outlined),
          onPressed: () => controller.setReadingTheme(nextTheme),
        ),
        IconButton(
          tooltip: 'تمرير تلقائي',
          icon: const Icon(Icons.keyboard_double_arrow_down),
          onPressed: onToggleAutoScroll,
        ),
        IconButton(
          tooltip: 'ملء الشاشة',
          icon: const Icon(Icons.fullscreen),
          onPressed: onFullScreen,
        ),
      ],
    );
  }
}

/// Shown while the page moves by itself, also in full screen.
class AutoScrollControls extends ConsumerWidget {
  const AutoScrollControls({
    required this.colors,
    required this.onStop,
    super.key,
  });

  static const List<String> speedLabels = ['بطيء', 'متوسط', 'سريع'];

  final MushafThemeColors colors;
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final speed = ref
        .watch(mushafSettingsControllerProvider)
        .autoScrollSpeedIdx
        .clamp(0, 2);
    return ReaderPill(
      colors: colors,
      children: [
        IconButton(
          tooltip: 'إيقاف التمرير التلقائي',
          icon: const Icon(Icons.pause),
          onPressed: onStop,
        ),
        TextButton(
          style: TextButton.styleFrom(foregroundColor: colors.ink),
          onPressed: () => ref
              .read(mushafSettingsControllerProvider.notifier)
              .setAutoScrollSpeedIdx((speed + 1) % speedLabels.length),
          child: Text('السرعة: ${speedLabels[speed]}'),
        ),
      ],
    );
  }
}

/// A floating capsule in the colours of the page.
class ReaderPill extends StatelessWidget {
  const ReaderPill({required this.colors, required this.children, super.key});

  final MushafThemeColors colors;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Color.alphaBlend(
        colors.marker.withValues(alpha: 0.12),
        colors.background,
      ),
      shape: StadiumBorder(
        side: BorderSide(color: colors.marker.withValues(alpha: 0.6)),
      ),
      child: IconButtonTheme(
        data: IconButtonThemeData(
          style: IconButton.styleFrom(foregroundColor: colors.ink),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          child: Row(mainAxisSize: MainAxisSize.min, children: children),
        ),
      ),
    );
  }
}
