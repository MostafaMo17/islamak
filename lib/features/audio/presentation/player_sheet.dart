import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/constants/quran_ref.dart';
import 'package:sakina/core/router/app_routes.dart';
import 'package:sakina/core/theme/app_tokens.dart';
import 'package:sakina/core/theme/app_typography.dart';
import 'package:sakina/core/utils/arabic_digits.dart';
import 'package:sakina/features/audio/application/recitation_controller.dart';
import 'package:sakina/features/audio/domain/repeat_plan.dart';
import 'package:sakina/features/audio/presentation/reciter_sheet.dart';
import 'package:sakina/features/audio/presentation/widgets/mini_player.dart';
import 'package:sakina/shared/widgets/app_bottom_sheet.dart';
import 'package:sakina/shared/widgets/section_header.dart';

/// Everything about the running recitation, with repeating for memorisation.
Future<void> showPlayerSheet(BuildContext context) => showAppBottomSheet<void>(
  context,
  title: 'التلاوة',
  builder: (_) => const _Player(),
);

class _Player extends ConsumerWidget {
  const _Player();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recitation = ref.watch(recitationControllerProvider);
    if (recitation == null) {
      return const Text('انتهت التلاوة.', textAlign: TextAlign.center);
    }
    final text = Theme.of(context).textTheme;
    final controller = ref.read(recitationControllerProvider.notifier);
    final ayah = recitation.ayah;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        Text(
          'سورة ${recitation.surah.nameAr}',
          style: text.headlineSmall,
          textAlign: TextAlign.center,
        ),
        Text(
          ayah == null
              ? 'تُتلى السورة كاملة'
              : 'الآية $ayah من ${recitation.surah.ayahCount}'.toArabicDigits(),
          style: text.bodyMedium,
          textAlign: TextAlign.center,
        ),
        _PositionSlider(
          position: recitation.position,
          duration: recitation.duration,
          onSeek: controller.seek,
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: AppSpacing.md,
          children: [
            // In reading direction: the previous one is on the right.
            IconButton(
              tooltip: 'الآية السابقة',
              icon: const Icon(Icons.skip_next),
              onPressed: controller.previous,
            ),
            PlayPauseButton(
              recitation.status,
              onPressed: controller.toggle,
              size: 48,
            ),
            IconButton(
              tooltip: ayah == null ? 'السورة التالية' : 'الآية التالية',
              icon: const Icon(Icons.skip_previous),
              onPressed: controller.next,
            ),
          ],
        ),
        if (ayah != null) ...[
          const SectionHeader('تكرار الآية للحفظ'),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final repeat in RepeatPlan.choices)
                ChoiceChip(
                  label: Text(switch (repeat) {
                    1 => 'مرة',
                    RepeatPlan.endless => 'بلا توقف',
                    _ => '$repeat مرات'.toArabicDigits(),
                  }),
                  showCheckmark: false,
                  selected: recitation.ayahRepeat == repeat,
                  onSelected: (_) => controller.setAyahRepeat(repeat),
                ),
            ],
          ),
        ],
        const SectionHeader('بعد نهاية السورة'),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final choice in AfterSurah.values)
              ChoiceChip(
                label: Text(choice.labelAr),
                showCheckmark: false,
                selected: recitation.afterSurah == choice,
                onSelected: (_) => controller.setAfterSurah(choice),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        OutlinedButton(
          onPressed: () => showReciterSheet(context),
          child: Text(
            'القارئ: ${recitation.reciter.nameAr}'
            ' (${recitation.reciter.styleAr})',
          ),
        ),
        OutlinedButton(
          onPressed: () {
            final router = GoRouter.of(context);
            Navigator.pop(context);
            router.go(
              AppRoutes.quranAyah(ayahIdOf(recitation.surah.id, ayah ?? 1)),
            );
          },
          child: const Text('افتح في المصحف'),
        ),
      ],
    );
  }
}

/// Follows the recitation, except while a finger is on it.
class _PositionSlider extends StatefulWidget {
  const _PositionSlider({
    required this.position,
    required this.duration,
    required this.onSeek,
  });

  final int position;
  final int duration;
  final ValueChanged<int> onSeek;

  @override
  State<_PositionSlider> createState() => _PositionSliderState();
}

class _PositionSliderState extends State<_PositionSlider> {
  double? _dragged;

  static String _clock(int milliseconds) {
    final time = Duration(milliseconds: milliseconds);
    String two(int value) => '$value'.padLeft(2, '0');
    final hours = time.inHours == 0 ? '' : '${time.inHours}:';
    return '$hours${two(time.inMinutes % 60)}:${two(time.inSeconds % 60)}'
        .toArabicDigits();
  }

  @override
  Widget build(BuildContext context) {
    final max = widget.duration.toDouble();
    final value = _dragged ?? widget.position.toDouble();
    final style = AppTypography.tabular(
      Theme.of(context).textTheme.labelMedium!,
    );
    return Column(
      children: [
        Slider(
          value: value.clamp(0, max),
          max: max == 0 ? 1 : max,
          onChanged: max == 0
              ? null
              : (value) => setState(() => _dragged = value),
          onChangeEnd: (value) {
            widget.onSeek(value.round());
            setState(() => _dragged = null);
          },
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(_clock(value.round()), style: style),
            Text(_clock(widget.duration), style: style),
          ],
        ),
      ],
    );
  }
}
