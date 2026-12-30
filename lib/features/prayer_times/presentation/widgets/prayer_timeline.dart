import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/constants/app_enums.dart';
import 'package:sakina/core/services/haptics_service.dart';
import 'package:sakina/core/theme/app_tokens.dart';
import 'package:sakina/core/theme/app_typography.dart';
import 'package:sakina/core/utils/time_formatter.dart';
import 'package:sakina/features/prayer_times/application/adhan_settings_controller.dart';
import 'package:sakina/features/prayer_times/domain/prayer_calendar.dart';
import 'package:sakina/shared/widgets/calm_card.dart';
import 'package:sakina/shared/widgets/ticking_builder.dart';

/// Today's prayers and sunrise, top to bottom, with the next one highlighted.
class PrayerTimeline extends StatelessWidget {
  const PrayerTimeline({required this.calendar, super.key});

  final PrayerCalendar calendar;

  @override
  Widget build(BuildContext context) {
    return CalmCard(
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: TickingBuilder(
        every: const Duration(minutes: 1),
        builder: (context, now) {
          final moment = calendar.momentAt(now);
          return Column(
            children: [
              for (final slot in PrayerSlot.values)
                _PrayerRow(slot: slot, moment: moment),
            ],
          );
        },
      ),
    );
  }
}

class _PrayerRow extends ConsumerWidget {
  const _PrayerRow({required this.slot, required this.moment});

  final PrayerSlot slot;
  final PrayerMoment moment;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final time = moment.today[slot];
    // After Isha the next prayer is tomorrow's, which is not in this list.
    final isNext = moment.isNextToday && moment.next == slot;
    final isCurrent = moment.current == slot;
    final isPast = !isCurrent && !time.isAfter(moment.localNow);
    final color = isNext
        ? scheme.onPrimaryContainer
        : isPast
        ? scheme.onSurfaceVariant
        : scheme.onSurface;
    final tag = isNext
        ? 'التالية'
        : isCurrent
        ? 'الآن'
        : null;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: isNext ? scheme.primaryContainer : null,
        borderRadius: BorderRadius.circular(AppRadius.field),
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            CustomPaint(
              painter: _MarkerPainter(
                isFirst: slot == PrayerSlot.values.first,
                isLast: slot == PrayerSlot.values.last,
                isReached: isPast || isCurrent,
                line: scheme.outlineVariant,
                dot: isNext || isCurrent
                    ? scheme.secondary
                    : scheme.outlineVariant,
              ),
              child: const SizedBox(width: 32, height: double.infinity),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      slot.labelAr,
                      style: theme.textTheme.titleMedium!.copyWith(
                        color: color,
                      ),
                    ),
                    if (tag != null)
                      Text(
                        tag,
                        style: theme.textTheme.labelSmall!.copyWith(
                          color: color,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Text(
              TimeFormatter.time12h(time),
              style: AppTypography.tabular(theme.textTheme.titleMedium!)
                  .copyWith(color: color),
            ),
            // Sunrise has no adhan, so there is nothing to mute.
            if (slot.isPrayer)
              _AdhanToggle(slot: slot)
            else
              const SizedBox.square(dimension: kMinInteractiveDimension),
          ],
        ),
      ),
    );
  }
}

class _AdhanToggle extends ConsumerWidget {
  const _AdhanToggle({required this.slot});

  final PrayerSlot slot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final isEnabled = ref.watch(
      adhanSettingsControllerProvider.select(
        (s) => s.enabledSlots.contains(slot),
      ),
    );
    return IconButton(
      tooltip: isEnabled
          ? 'كتم أذان ${slot.labelAr}'
          : 'تفعيل أذان ${slot.labelAr}',
      color: isEnabled ? scheme.primary : scheme.onSurfaceVariant,
      icon: Icon(
        isEnabled
            ? Icons.notifications_active_outlined
            : Icons.notifications_off_outlined,
      ),
      onPressed: () {
        ref.read(hapticsServiceProvider).selection();
        ref
            .read(adhanSettingsControllerProvider.notifier)
            .setAdhanEnabled(slot, !isEnabled);
      },
    );
  }
}

/// One dot on the line that connects the rows.
class _MarkerPainter extends CustomPainter {
  const _MarkerPainter({
    required this.isFirst,
    required this.isLast,
    required this.isReached,
    required this.line,
    required this.dot,
  });

  final bool isFirst;
  final bool isLast;
  final bool isReached;
  final Color line;
  final Color dot;

  @override
  void paint(Canvas canvas, Size size) {
    const radius = 5.0;
    final center = size.center(Offset.zero);
    final linePaint = Paint()
      ..color = line
      ..strokeWidth = 1;
    if (!isFirst) {
      canvas.drawLine(
        Offset(center.dx, 0),
        center.translate(0, -radius),
        linePaint,
      );
    }
    if (!isLast) {
      canvas.drawLine(
        center.translate(0, radius),
        Offset(center.dx, size.height),
        linePaint,
      );
    }
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = dot
        ..strokeWidth = 1.5
        ..style = isReached ? PaintingStyle.fill : PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(_MarkerPainter oldDelegate) =>
      oldDelegate.isReached != isReached ||
      oldDelegate.line != line ||
      oldDelegate.dot != dot;
}
