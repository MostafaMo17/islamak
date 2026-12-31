import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/theme/app_tokens.dart';
import 'package:sakina/core/utils/arabic_digits.dart';
import 'package:sakina/features/audio/application/recitation_controller.dart';
import 'package:sakina/features/audio/presentation/player_sheet.dart';

/// A quiet bar above the tabs. Takes no space at all while nothing is open.
class MiniPlayer extends ConsumerWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recitation = ref.watch(recitationControllerProvider);
    if (recitation == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final controller = ref.read(recitationControllerProvider.notifier);
    final ayah = recitation.ayah;
    final duration = recitation.duration;
    return Material(
      color: scheme.primaryContainer,
      child: InkWell(
        onTap: () => showPlayerSheet(context),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            LinearProgressIndicator(
              value: duration == 0
                  ? 0
                  : (recitation.position / duration).clamp(0, 1),
              minHeight: 2,
              color: scheme.secondary,
              backgroundColor: scheme.outlineVariant,
              stopIndicatorRadius: 0,
              trackGap: 0,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              child: Row(
                children: [
                  PlayPauseButton(
                    recitation.status,
                    onPressed: controller.toggle,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'سورة ${recitation.surah.nameAr}'
                                  '${ayah == null ? '' : '، الآية $ayah'}'
                              .toArabicDigits(),
                          style: theme.textTheme.titleSmall!.copyWith(
                            color: scheme.onPrimaryContainer,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          recitation.status == RecitationStatus.failed
                              ? 'تعذّر التشغيل. تحقّق من الاتصال وحاول مجددًا.'
                              : recitation.reciter.nameAr,
                          style: theme.textTheme.bodySmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'إغلاق المشغّل',
                    icon: const Icon(Icons.close),
                    onPressed: controller.stop,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PlayPauseButton extends StatelessWidget {
  const PlayPauseButton(
    this.status, {
    required this.onPressed,
    this.size = 28,
    super.key,
  });

  final RecitationStatus status;
  final VoidCallback onPressed;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    if (status == RecitationStatus.loading) {
      return SizedBox.square(
        dimension: size + 20,
        child: Center(
          child: Semantics(
            label: 'جارٍ التحضير',
            child: Icon(
              Icons.hourglass_top_outlined,
              size: size * 0.8,
              color: scheme.onSurfaceVariant,
            ),
          ),
        ),
      );
    }
    final (tooltip, icon) = switch (status) {
      RecitationStatus.playing => ('إيقاف مؤقت', Icons.pause),
      RecitationStatus.failed => ('إعادة المحاولة', Icons.refresh),
      _ => ('تشغيل', Icons.play_arrow),
    };
    return IconButton(
      tooltip: tooltip,
      iconSize: size,
      color: scheme.primary,
      icon: Icon(icon),
      onPressed: onPressed,
    );
  }
}
