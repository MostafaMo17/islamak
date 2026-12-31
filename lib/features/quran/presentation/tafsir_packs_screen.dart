import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/error/app_failure.dart';
import 'package:sakina/core/error/result.dart';
import 'package:sakina/core/services/text_file_service.dart';
import 'package:sakina/core/theme/app_tokens.dart';
import 'package:sakina/core/utils/arabic_digits.dart';
import 'package:sakina/core/utils/file_size.dart';
import 'package:sakina/features/quran/application/tafsir_providers.dart';
import 'package:sakina/features/quran/domain/tafsir_source.dart';
import 'package:sakina/shared/widgets/app_page.dart';
import 'package:sakina/shared/widgets/calm_card.dart';
import 'package:sakina/shared/widgets/confirm_dialog.dart';
import 'package:sakina/shared/widgets/section_header.dart';
import 'package:sakina/shared/widgets/thin_progress_bar.dart';

/// Which tafsirs are on the phone, and which can be added.
class TafsirPacksScreen extends ConsumerWidget {
  const TafsirPacksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final sources =
        ref.watch(tafsirSourcesProvider).value ?? const [TafsirSource.muyassar];
    final installed = {for (final source in sources) source.id};
    final offers = [
      for (final offer in TafsirOffer.all)
        if (!installed.contains(offer.id)) offer,
    ];
    return AppPage(
      title: 'التفاسير الإضافية',
      children: [
        Text(
          'اضغط على أي آية في المصحف لتقرأ تفسيرها، ومن هناك تنتقل بين التفاسير '
          'التي على هاتفك.',
          style: text.bodySmall,
        ),
        const SectionHeader('على هاتفك'),
        for (final source in sources) _InstalledCard(source),
        if (offers.isNotEmpty) const SectionHeader('متاح للتنزيل'),
        for (final offer in offers) _OfferCard(offer),
        const SectionHeader('من ملف'),
        const _ImportCard(),
      ],
    );
  }
}

class _InstalledCard extends ConsumerWidget {
  const _InstalledCard(this.source);

  final TafsirSource source;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final isBundled = source.id == TafsirSource.muyassar.id;
    return CalmCard(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(source.nameAr, style: text.titleMedium),
                Text(
                  isBundled
                      ? 'مدمج مع التطبيق'
                      : 'يعمل دون إنترنت، ${formatFileSize(source.storedBytes)}',
                  style: text.bodySmall,
                ),
              ],
            ),
          ),
          if (!isBundled)
            IconButton(
              tooltip: 'حذف ${source.nameAr}',
              icon: const Icon(Icons.delete_outline),
              onPressed: () async {
                final confirmed = await showConfirmDialog(
                  context,
                  title: 'حذف ${source.nameAr}؟',
                  message:
                      'تتوفر مساحته على هاتفك، ويبقى التفسير الميسر كما هو. '
                      'يمكنك إضافته مرة أخرى في أي وقت.',
                  confirmLabel: 'حذف',
                );
                if (confirmed) {
                  await ref
                      .read(tafsirPacksControllerProvider.notifier)
                      .delete(source);
                }
              },
            ),
        ],
      ),
    );
  }
}

class _OfferCard extends ConsumerWidget {
  const _OfferCard(this.offer);

  final TafsirOffer offer;

  static String _message(AppFailure failure) => switch (failure.kind) {
    AppFailureKind.invalidData =>
      'وصل ملف غير مكتمل، فلم يتغير شيء. حاول لاحقًا.',
    AppFailureKind.notFound => 'لم يعد الملف موجودًا على موقعه.',
    AppFailureKind.platform => 'لا توجد مساحة كافية على الهاتف.',
    _ => 'انقطع الاتصال. حاول مرة أخرى، وسيُكمل من حيث توقف.',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final state = ref.watch(tafsirPacksControllerProvider);
    final controller = ref.read(tafsirPacksControllerProvider.notifier);
    final isRunning = state.runningId == offer.id;
    final failure = state.failures[offer.id];
    return CalmCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          Text(offer.nameAr, style: text.titleMedium),
          Text('${offer.authorAr}\n${offer.sourceAr}', style: text.bodySmall),
          Text(
            'التنزيل نحو ${formatFileSize(offer.downloadBytes)}، ويشغل '
            '${formatFileSize(offer.storedBytes)} على هاتفك',
            style: text.labelMedium,
          ),
          if (failure != null)
            Text(
              _message(failure),
              style: text.bodySmall!.copyWith(color: theme.colorScheme.error),
            ),
          if (isRunning) ...[
            ThinProgressBar(state.progress),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'جارٍ التنزيل ${(state.progress * 100).round()}٪، أبقِ '
                            'التطبيق مفتوحًا'
                        .toArabicDigits(),
                    style: text.bodySmall,
                  ),
                ),
                TextButton(
                  onPressed: controller.cancel,
                  child: const Text('إلغاء'),
                ),
              ],
            ),
          ] else
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: FilledButton.tonalIcon(
                icon: const Icon(Icons.download_outlined, size: 18),
                label: Text(failure == null ? 'تنزيل' : 'حاول مرة أخرى'),
                // One at a time.
                onPressed: state.runningId == null
                    ? () => controller.download(offer)
                    : null,
              ),
            ),
        ],
      ),
    );
  }
}

class _ImportCard extends ConsumerStatefulWidget {
  const _ImportCard();

  @override
  ConsumerState<_ImportCard> createState() => _ImportCardState();
}

class _ImportCardState extends ConsumerState<_ImportCard> {
  bool _isImporting = false;
  String? _message;

  Future<void> _import() async {
    final String json;
    switch (await ref.read(textFileServiceProvider).openJson()) {
      case Ok(value: final source?):
        json = source;
      case Ok():
        return;
      case Err():
        if (mounted) setState(() => _message = 'تعذّر فتح الملف.');
        return;
    }
    if (!mounted) return;
    setState(() {
      _isImporting = true;
      _message = null;
    });
    final result = await ref
        .read(tafsirPacksControllerProvider.notifier)
        .importFile(json);
    if (!mounted) return;
    setState(() {
      _isImporting = false;
      _message = switch (result) {
        Ok(value: final name) => 'أُضيف «$name».',
        Err(:final failure) when failure.kind == AppFailureKind.invalidData =>
          'الملف غير صالح (${failure.message}). لم يتغير شيء.'.toArabicDigits(),
        Err() => 'لا توجد مساحة كافية على الهاتف.',
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return CalmCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          Text(
            'أضف تفسيرًا آخر من ملف JSON تثق بمصدره. يُقبل فقط إن كان فيه تفسير كل '
            'آيات المصحف، بالصيغة الموضحة في DATA_SCHEMA.md.',
            style: text.bodySmall,
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: OutlinedButton.icon(
              icon: const Icon(Icons.file_open_outlined, size: 18),
              label: Text(_isImporting ? 'جارٍ الاستيراد…' : 'اختيار ملف'),
              onPressed: _isImporting ? null : _import,
            ),
          ),
          if (_message case final message?)
            Text(message, style: text.bodyMedium),
        ],
      ),
    );
  }
}
