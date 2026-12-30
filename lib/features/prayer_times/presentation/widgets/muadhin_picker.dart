import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/constants/app_enums.dart';
import 'package:sakina/core/error/app_failure.dart';
import 'package:sakina/core/services/haptics_service.dart';
import 'package:sakina/core/theme/app_tokens.dart';
import 'package:sakina/features/prayer_times/application/adhan_device_providers.dart';
import 'package:sakina/features/prayer_times/application/adhan_settings_controller.dart';

/// The voices with a preview button, and the user's own sound.
class MuadhinPicker extends ConsumerWidget {
  const MuadhinPicker({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final voices = ref.watch(adhanVoicesProvider).value;
    return Column(
      children: [
        for (final muadhin in Muadhin.values)
          if (muadhin != Muadhin.custom)
            _VoiceTile(
              muadhin: muadhin,
              subtitle: muadhin.descriptionAr,
              isAvailable: voices?.available.contains(muadhin) ?? false,
              // Without a native side there is nothing to say about files.
              isStatusKnown: voices != null,
            ),
        if (voices != null) ...[
          if (voices.available.contains(Muadhin.custom))
            _VoiceTile(
              muadhin: Muadhin.custom,
              subtitle: voices.customName ?? Muadhin.custom.descriptionAr,
              isAvailable: true,
              isStatusKnown: true,
            ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _pick(context, ref),
                icon: const Icon(Icons.library_music_outlined, size: 18),
                label: const Text('اختر صوت شيخ من جهازك (MP3)'),
              ),
            ),
          ),
        ],
      ],
    );
  }

  static Future<void> _pick(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final failure = await ref.read(customAdhanProvider).pick();
    if (failure == null) return;
    messenger
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(
            failure.kind == AppFailureKind.invalidData
                ? 'لا يمكن تشغيل هذا الملف. جرّب ملف MP3 آخر.'
                : 'تعذّر فتح ملفات الهاتف.',
          ),
        ),
      );
  }
}

class _VoiceTile extends ConsumerWidget {
  const _VoiceTile({
    required this.muadhin,
    required this.subtitle,
    required this.isAvailable,
    required this.isStatusKnown,
  });

  final Muadhin muadhin;
  final String subtitle;
  final bool isAvailable;
  final bool isStatusKnown;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isSelected = ref.watch(
      adhanSettingsControllerProvider.select((s) => s.muadhin == muadhin),
    );
    final isPlaying = ref.watch(adhanPreviewProvider) == muadhin;
    return ListTile(
      selected: isSelected,
      leading: Icon(
        isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
        color: isSelected ? scheme.primary : scheme.onSurfaceVariant,
      ),
      title: Text(muadhin.labelAr),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(subtitle),
          if (isStatusKnown)
            Text(
              isAvailable ? 'جاهز' : 'أضف الملف أو اختر من جهازك',
              style: theme.textTheme.labelSmall!.copyWith(
                color: isAvailable ? scheme.primary : scheme.onSurfaceVariant,
              ),
            ),
        ],
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isAvailable)
            IconButton(
              tooltip: isPlaying
                  ? 'إيقاف التجربة'
                  : 'استمع: ${muadhin.labelAr}',
              color: scheme.primary,
              icon: Icon(
                isPlaying
                    ? Icons.stop_circle_outlined
                    : Icons.play_circle_outline,
              ),
              onPressed: () =>
                  ref.read(adhanPreviewProvider.notifier).toggle(muadhin),
            ),
          if (muadhin == Muadhin.custom)
            IconButton(
              tooltip: 'حذف الصوت',
              icon: const Icon(Icons.delete_outline),
              onPressed: () => ref.read(customAdhanProvider).clear(),
            ),
        ],
      ),
      onTap: () {
        ref.read(hapticsServiceProvider).selection();
        ref.read(adhanSettingsControllerProvider.notifier).setMuadhin(muadhin);
      },
    );
  }
}
