import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/services/haptics_service.dart';
import 'package:sakina/core/theme/app_tokens.dart';
import 'package:sakina/core/utils/arabic_digits.dart';
import 'package:sakina/core/utils/clock.dart';
import 'package:sakina/core/utils/hijri_formatter.dart';
import 'package:sakina/features/tracker/application/tracker_providers.dart';
import 'package:sakina/features/tracker/domain/worship_log.dart';
import 'package:sakina/shared/widgets/app_page.dart';
import 'package:sakina/shared/widgets/calm_card.dart';
import 'package:sakina/shared/widgets/lapis_card.dart';
import 'package:sakina/shared/widgets/section_header.dart';

/// Tick off today's worship, or a day of the past week. It only ever encourages:
/// a day without marks looks quiet, not wrong.
class TrackerScreen extends ConsumerStatefulWidget {
  const TrackerScreen({super.key});

  @override
  ConsumerState<TrackerScreen> createState() => _TrackerScreenState();
}

class _TrackerScreenState extends ConsumerState<TrackerScreen> {
  /// 0 is today, 6 the first day of the strip.
  int _daysAgo = 0;

  @override
  Widget build(BuildContext context) {
    final today = ref.watch(todayProvider);
    final logs = ref.watch(worshipLogsProvider).value ?? const {};
    final day = DateTime(today.year, today.month, today.day - _daysAgo);
    final log = logs[day] ?? const WorshipLog();
    return AppPage(
      title: 'متابعة العبادة',
      children: [
        _WeekCard(
          logs: logs,
          today: today,
          selected: day,
          onSelected: (daysAgo) => setState(() => _daysAgo = daysAgo),
        ),
        SectionHeader(
          _daysAgo == 0
              ? 'صلوات اليوم'
              : 'صلوات ${HijriFormatter.weekday(day)}',
        ),
        CalmCard(
          child: Row(
            children: [
              for (final mark in WorshipMark.prayers)
                Expanded(
                  child: _MarkButton(day: day, mark: mark, log: log),
                ),
            ],
          ),
        ),
        const SectionHeader('الأذكار والقرآن'),
        CalmCard(
          child: Row(
            children: [
              for (final mark in WorshipMark.others)
                Expanded(
                  child: _MarkButton(day: day, mark: mark, log: log),
                ),
            ],
          ),
        ),
        Text(
          'هذه المتابعة لك وحدك، ولا تغادر هاتفك. اضغط على يوم من الأسبوع '
          'لتكمل ما نسيت تعليمه.',
          style: Theme.of(context).textTheme.bodySmall,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _WeekCard extends StatelessWidget {
  const _WeekCard({
    required this.logs,
    required this.today,
    required this.selected,
    required this.onSelected,
  });

  final Map<DateTime, WorshipLog> logs;
  final DateTime today;
  final DateTime selected;

  /// With how many days ago it was.
  final ValueChanged<int> onSelected;

  static String _message(int streak) => switch (streak) {
    0 => 'ابدأ بما تيسّر، وكل صلاة خير.',
    1 => 'يوم كامل، تقبّل الله منك.',
    2 => 'يومان متتاليان، تقبّل الله منك.',
    <= 10 => '$streak أيام متتالية، ثبّتك الله.',
    _ => '$streak يومًا متتاليًا، ثبّتك الله.',
  }.toArabicDigits();

  @override
  Widget build(BuildContext context) {
    return LapisCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Builder(
        builder: (context) => Column(
          spacing: AppSpacing.md,
          children: [
            Text(
              _message(streakOf(logs, today)),
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            Row(
              // A name that had to shrink must not lift its ring.
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var daysAgo = 6; daysAgo >= 0; daysAgo--)
                  Expanded(
                    child: _DayDot(
                      day: DateTime(
                        today.year,
                        today.month,
                        today.day - daysAgo,
                      ),
                      logs: logs,
                      selected: selected,
                      onTap: () => onSelected(daysAgo),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DayDot extends StatelessWidget {
  const _DayDot({
    required this.day,
    required this.logs,
    required this.selected,
    required this.onTap,
  });

  final DateTime day;
  final Map<DateTime, WorshipLog> logs;
  final DateTime selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final log = logs[day] ?? const WorshipLog();
    final name = HijriFormatter.weekday(day);
    return Semantics(
      button: true,
      selected: day == selected,
      label: '$name، ${log.prayerCount} من 5'.toArabicDigits(),
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.field),
        child: Padding(
          // The space at the sides keeps large names apart.
          padding: const EdgeInsets.symmetric(
            vertical: AppSpacing.xs,
            horizontal: AppSpacing.xs / 2,
          ),
          child: Column(
            spacing: AppSpacing.sm,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  // Without the article, seven names fit next to each other.
                  name.replaceFirst('ال', ''),
                  style: theme.textTheme.labelSmall!.copyWith(
                    color: day == selected
                        ? scheme.secondary
                        : scheme.onSurfaceVariant,
                  ),
                ),
              ),
              SizedBox.square(
                dimension: 26,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CircularProgressIndicator(
                      value: log.prayerCount / WorshipMark.prayers.length,
                      strokeWidth: 3,
                      color: scheme.secondary,
                      backgroundColor: scheme.onSurface.withValues(alpha: 0.3),
                    ),
                    if (log.hasAllPrayers)
                      Icon(Icons.check, size: 16, color: scheme.secondary),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MarkButton extends ConsumerWidget {
  const _MarkButton({required this.day, required this.mark, required this.log});

  final DateTime day;
  final WorshipMark mark;
  final WorshipLog log;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDone = log.marks.contains(mark);
    return Semantics(
      button: true,
      checked: isDone,
      label: mark.labelAr,
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.field),
        onTap: () {
          final haptics = ref.read(hapticsServiceProvider);
          (isDone ? haptics.selection() : haptics.light()).ignore();
          ref
              .read(trackerRepositoryProvider)
              .setMark(day, mark, isDone: !isDone);
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          child: Column(
            spacing: AppSpacing.sm,
            children: [
              AnimatedContainer(
                duration: AppMotion.standard,
                curve: AppMotion.curve,
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isDone ? scheme.primary : null,
                  border: Border.all(
                    color: isDone ? scheme.secondary : scheme.outline,
                    width: 2,
                  ),
                ),
                child: isDone
                    ? Icon(Icons.check, color: scheme.onPrimary)
                    : null,
              ),
              Text(
                mark.labelAr,
                style: theme.textTheme.labelMedium,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
