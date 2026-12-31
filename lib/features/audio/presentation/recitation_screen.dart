import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/error/app_failure.dart';
import 'package:sakina/core/theme/app_tokens.dart';
import 'package:sakina/core/utils/arabic_digits.dart';
import 'package:sakina/core/utils/file_size.dart';
import 'package:sakina/features/audio/application/audio_providers.dart';
import 'package:sakina/features/audio/application/recitation_controller.dart';
import 'package:sakina/features/audio/application/surah_downloads.dart';
import 'package:sakina/features/audio/domain/reciter.dart';
import 'package:sakina/features/audio/presentation/reciter_sheet.dart';
import 'package:sakina/shared/widgets/calm_link_card.dart';
import 'package:sakina/shared/widgets/confirm_dialog.dart';
import 'package:sakina/shared/widgets/number_star.dart';

/// Every surah of the chosen reciter: listen, keep on the phone, delete.
class RecitationScreen extends ConsumerWidget {
  const RecitationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reciter = ref.watch(reciterProvider).value;
    final surahs = ref.watch(surahInfosProvider).value ?? const [];
    return Scaffold(
      appBar: AppBar(title: const Text('التلاوة')),
      body: reciter == null
          ? const SizedBox.shrink()
          : ListView.builder(
              padding: const EdgeInsets.all(AppSpacing.md),
              itemCount: surahs.length + 1,
              itemBuilder: (_, index) => index == 0
                  ? _Header(reciter: reciter)
                  : _SurahRow(reciter: reciter, surah: surahs[index - 1]),
            ),
    );
  }
}

class _Header extends ConsumerWidget {
  const _Header({required this.reciter});

  final Reciter reciter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final downloads = ref.watch(surahDownloadsProvider).value;
    final used = downloads?.usedBytes ?? 0;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          CalmLinkCard(
            icon: Icons.record_voice_over_outlined,
            title: reciter.nameAr,
            subtitle: '${reciter.styleAr}، اضغط لتغيير القارئ',
            onTap: () => showReciterSheet(context),
          ),
          Row(
            children: [
              Expanded(
                child: Text(
                  used == 0
                      ? 'لا توجد سور محمّلة. اضغط على أي سورة لتستمع إليها عبر '
                            'الإنترنت.'
                      : 'المساحة المستخدمة: ${formatFileSize(used)}، '
                                '${downloads!.bytes.length} سورة'
                            .toArabicDigits(),
                  style: text.bodySmall,
                ),
              ),
              if (used > 0)
                TextButton(
                  onPressed: () async {
                    final confirmed = await showConfirmDialog(
                      context,
                      title: 'حذف كل التلاوات؟',
                      message:
                          'تُحذف السور المحمّلة لكل القرّاء، ويمكنك تحميلها مرة '
                          'أخرى.',
                      confirmLabel: 'حذف الكل',
                    );
                    if (confirmed) {
                      await ref
                          .read(surahDownloadsProvider.notifier)
                          .deleteAll();
                    }
                  },
                  child: const Text('حذف الكل'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SurahRow extends ConsumerWidget {
  const _SurahRow({required this.reciter, required this.surah});

  final Reciter reciter;
  final SurahInfo surah;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final key = (reciterId: reciter.id, surahId: surah.id);
    final downloads = ref.watch(surahDownloadsProvider).value;
    final controller = ref.read(surahDownloadsProvider.notifier);
    final isOpen = ref.watch(
      recitationControllerProvider.select(
        (r) => r?.surah.id == surah.id && r?.reciter.id == reciter.id,
      ),
    );
    final bytes = downloads?.bytes[key];
    final failure = downloads?.failures[key];
    final place = downloads?.queue.indexOf(key) ?? -1;
    final progress = place == 0 ? downloads!.progress : null;
    final size = bytes ?? reciter.sizeOf(surah.id);

    final detail = switch (place) {
      0 => 'جارٍ التحميل ${((progress ?? 0) * 100).round()}٪'.toArabicDigits(),
      > 0 => 'في انتظار التحميل',
      _ when bytes != null => 'محمّلة، ${formatFileSize(bytes)}',
      _ when failure != null =>
        failure.kind == AppFailureKind.platform
            ? 'لا توجد مساحة كافية على الهاتف'
            : 'لم يكتمل التحميل. حاول مرة أخرى.',
      _ => size == null ? 'عبر الإنترنت' : formatFileSize(size),
    };
    return ListTile(
      contentPadding: EdgeInsets.zero,
      selected: isOpen,
      leading: NumberStar(surah.id),
      title: Text('سورة ${surah.nameAr}'),
      subtitle: Text(detail),
      trailing: place >= 0
          ? IconButton(
              tooltip: 'إلغاء التحميل',
              icon: SizedBox.square(
                dimension: 24,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CircularProgressIndicator(
                      value: progress ?? 0,
                      strokeWidth: 2,
                      color: scheme.secondary,
                      backgroundColor: scheme.outlineVariant,
                    ),
                    const Icon(Icons.close, size: 14),
                  ],
                ),
              ),
              onPressed: () => controller.cancel(reciter, surah.id),
            )
          : bytes != null
          ? IconButton(
              tooltip: 'حذف سورة ${surah.nameAr}',
              icon: Icon(Icons.download_done, color: scheme.primary),
              onPressed: () async {
                final confirmed = await showConfirmDialog(
                  context,
                  title: 'حذف سورة ${surah.nameAr}؟',
                  message: 'يمكنك تحميلها مرة أخرى في أي وقت.',
                  confirmLabel: 'حذف',
                );
                if (confirmed) await controller.delete(reciter, surah.id);
              },
            )
          : IconButton(
              tooltip: 'تحميل سورة ${surah.nameAr}',
              icon: const Icon(Icons.download_outlined),
              onPressed: () => controller.enqueue(reciter, surah.id),
            ),
      onTap: () => ref
          .read(recitationControllerProvider.notifier)
          .play(surahId: surah.id),
    );
  }
}
