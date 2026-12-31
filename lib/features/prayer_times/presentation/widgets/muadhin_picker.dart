import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/constants/app_enums.dart';
import 'package:sakina/core/error/app_failure.dart';
import 'package:sakina/core/services/haptics_service.dart';
import 'package:sakina/core/theme/app_tokens.dart';
import 'package:sakina/core/utils/arabic_digits.dart';
import 'package:sakina/core/utils/file_size.dart';
import 'package:sakina/features/prayer_times/application/adhan_device_providers.dart';
import 'package:sakina/features/prayer_times/application/adhan_settings_controller.dart';
import 'package:sakina/features/prayer_times/application/adhan_voice_library.dart';
import 'package:sakina/features/prayer_times/domain/adhan_voice_status.dart';
import 'package:sakina/features/prayer_times/presentation/widgets/voice_link_sheet.dart';
import 'package:sakina/shared/widgets/confirm_dialog.dart';
import 'package:sakina/shared/widgets/thin_progress_bar.dart';

/// The voices with what each one needs: preview, download, a link, or a file from
/// the phone.
class MuadhinPicker extends ConsumerWidget {
  const MuadhinPicker({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Without a native side nothing can be played, so files do not matter.
    final native = ref.watch(adhanVoicesProvider).value;
    final library = ref.watch(adhanVoiceLibraryProvider).value;
    return Column(
      children: [
        for (final voice in Muadhin.values)
          if (voice != Muadhin.custom)
            _VoiceTile(
              voice: voice,
              detail: voice.styleAr,
              status: native == null ? null : library?[voice],
            ),
        if (native != null) ...[
          if (native.available.contains(Muadhin.custom))
            _VoiceTile(
              voice: Muadhin.custom,
              detail: native.customName ?? Muadhin.custom.styleAr,
              status: const VoiceBundled(),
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
    required this.voice,
    required this.detail,
    required this.status,
  });

  final Muadhin voice;
  final String detail;

  /// `null` when it is unknown or does not matter.
  final AdhanVoiceStatus? status;

  String? get _badge => switch (status) {
    null => null,
    _ when voice == Muadhin.custom => 'جاهز',
    VoiceBundled() => 'مدمج',
    VoiceDownloaded(:final bytes) => 'محمّل، ${formatFileSize(bytes)}',
    VoiceDownloading(:final progress) =>
      progress == null
          ? 'جارٍ التحميل…'
          : 'جارٍ التحميل ${(progress * 100).round()}٪'.toArabicDigits(),
    VoiceDownloadable(:final failure?) => switch (failure.kind) {
      AppFailureKind.invalidData =>
        'الملف ليس تسجيلًا صالحًا. جرّب رابطًا آخر.',
      AppFailureKind.notFound => 'لم يعد الملف موجودًا على موقعه.',
      AppFailureKind.platform => 'لا توجد مساحة كافية على الهاتف.',
      _ => 'انقطع الاتصال. حاول مرة أخرى.',
    },
    VoiceDownloadable(:final sizeKb) =>
      sizeKb == null
          ? 'جاهز للتحميل'
          : 'جاهز للتحميل، ${formatFileSize(sizeKb * 1024)}',
    VoiceUnavailable() => 'غير متاح للتحميل: أضف رابطًا أو اختر من جهازك',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final status = this.status;
    final badge = _badge;
    final isSelected = ref.watch(
      adhanSettingsControllerProvider.select((s) => s.muadhin == voice),
    );
    return ListTile(
      selected: isSelected,
      leading: Icon(
        isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
        color: isSelected ? scheme.primary : scheme.onSurfaceVariant,
      ),
      title: Text(voice.labelAr),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(detail),
          // The licences ask to name the author wherever the sound is offered.
          if (!voice.isBundled && voice.licenseNote != null)
            Text(voice.licenseNote!, style: theme.textTheme.labelSmall),
          if (badge != null)
            Text(
              badge,
              style: theme.textTheme.labelSmall!.copyWith(
                color: status!.isReady
                    ? scheme.primary
                    : scheme.onSurfaceVariant,
              ),
            ),
          if (status case VoiceDownloading(:final progress))
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: ThinProgressBar(progress ?? 0),
            ),
        ],
      ),
      trailing: status == null
          ? null
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: _actions(context, ref, status),
            ),
      onTap: () {
        ref.read(hapticsServiceProvider).selection();
        ref.read(adhanSettingsControllerProvider.notifier).setMuadhin(voice);
      },
    );
  }

  List<Widget> _actions(
    BuildContext context,
    WidgetRef ref,
    AdhanVoiceStatus status,
  ) {
    final library = ref.read(adhanVoiceLibraryProvider.notifier);
    return [
      if (status.isReady) _PreviewButton(voice),
      switch (status) {
        VoiceDownloaded() => IconButton(
          tooltip: 'حذف الملف: ${voice.labelAr}',
          icon: const Icon(Icons.delete_outline),
          onPressed: () async {
            final confirmed = await showConfirmDialog(
              context,
              title: 'حذف الصوت؟',
              message: 'يمكنك تحميل «${voice.labelAr}» مرة أخرى في أي وقت.',
              confirmLabel: 'حذف',
            );
            if (confirmed) await library.delete(voice);
          },
        ),
        VoiceDownloading() => IconButton(
          tooltip: 'إلغاء التحميل',
          icon: const Icon(Icons.close),
          onPressed: () => library.cancel(voice),
        ),
        VoiceDownloadable() => IconButton(
          tooltip: 'تحميل: ${voice.labelAr}',
          icon: const Icon(Icons.download_outlined),
          onPressed: () => library.download(voice),
        ),
        VoiceUnavailable() => IconButton(
          tooltip: 'إضافة رابط: ${voice.labelAr}',
          icon: const Icon(Icons.add_link),
          onPressed: () async {
            final link = await showVoiceLinkSheet(context, voice);
            if (link == null) return;
            await library.setLink(voice, link);
            await library.download(voice);
          },
        ),
        VoiceBundled() when voice == Muadhin.custom => IconButton(
          tooltip: 'حذف الصوت',
          icon: const Icon(Icons.delete_outline),
          onPressed: () => ref.read(customAdhanProvider).clear(),
        ),
        VoiceBundled() => const SizedBox.shrink(),
      },
    ];
  }
}

class _PreviewButton extends ConsumerWidget {
  const _PreviewButton(this.voice);

  final Muadhin voice;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isPlaying = ref.watch(adhanPreviewProvider) == voice;
    return IconButton(
      tooltip: isPlaying ? 'إيقاف التجربة' : 'استمع: ${voice.labelAr}',
      color: Theme.of(context).colorScheme.primary,
      icon: Icon(
        isPlaying ? Icons.stop_circle_outlined : Icons.play_circle_outline,
      ),
      onPressed: () => ref.read(adhanPreviewProvider.notifier).toggle(voice),
    );
  }
}
