import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/constants/app_enums.dart';
import 'package:sakina/core/router/app_routes.dart';
import 'package:sakina/core/theme/app_tokens.dart';
import 'package:sakina/core/theme/app_typography.dart';
import 'package:sakina/core/theme/bookmark_colors.dart';
import 'package:sakina/core/utils/arabic_digits.dart';
import 'package:sakina/features/audio/audio.dart';
import 'package:sakina/features/quran/application/mushaf_settings_controller.dart';
import 'package:sakina/features/quran/application/quran_providers.dart';
import 'package:sakina/features/quran/application/tafsir_providers.dart';
import 'package:sakina/features/quran/domain/quran_models.dart';
import 'package:sakina/features/quran/domain/tafsir_source.dart';
import 'package:sakina/features/share_card/share_card.dart';
import 'package:sakina/shared/widgets/app_bottom_sheet.dart';
import 'package:sakina/shared/widgets/copy_text.dart';
import 'package:sakina/shared/widgets/section_header.dart';

/// Tafsir, bookmark, copy and share for one ayah.
Future<void> showAyahSheet(
  BuildContext context, {
  required Ayah ayah,
  required String surahName,
}) => showAppBottomSheet<void>(
  context,
  title: 'سورة $surahName، الآية ${ayah.number}'.toArabicDigits(),
  builder: (_) => _AyahDetails(ayah: ayah, surahName: surahName),
);

class _AyahDetails extends ConsumerWidget {
  const _AyahDetails({required this.ayah, required this.surahName});

  final Ayah ayah;
  final String surahName;

  String get _source =>
      'سورة $surahName، الآية ${ayah.number}'.toArabicDigits();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final settings = ref.watch(mushafSettingsControllerProvider);
    final tafsir = ref.watch(tafsirProvider(ayah.id));
    final source = ref.watch(tafsirSourceProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: theme.colorScheme.secondary.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(AppRadius.field),
            border: Border.all(
              color: theme.colorScheme.secondary.withValues(alpha: 0.4),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            child: Text(
              ayah.textWithNumber,
              style: AppTypography.quran(
                fontSize: settings.fontSize,
                color: theme.colorScheme.onSurface,
              ),
            ),
          ),
        ),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            Tooltip(
              message: 'نسخ الآية والتفسير',
              child: FilledButton.tonalIcon(
                icon: const Icon(Icons.copy_outlined, size: 18),
                label: const Text('نسخ'),
                onPressed: () => copyText(
                  context,
                  ref,
                  [
                    ayah.textWithNumber,
                    _source,
                    if (tafsir.value case (
                      :final text,
                      firstAyah: _,
                      lastAyah: _,
                    ))
                      '${source.nameAr}: $text',
                  ].join('\n'),
                ),
              ),
            ),
            Tooltip(
              message: 'مشاركة كبطاقة صورة',
              child: FilledButton.tonalIcon(
                icon: const Icon(Icons.image_outlined, size: 18),
                label: const Text('بطاقة صورة'),
                onPressed: () => showShareCard(
                  context,
                  ShareCardContent(
                    text: ayah.textWithNumber,
                    caption: _source,
                    isQuran: true,
                  ),
                ),
              ),
            ),
            Tooltip(
              message: 'تشغيل التلاوة',
              child: FilledButton.tonalIcon(
                icon: const Icon(Icons.play_arrow_outlined, size: 18),
                label: const Text('استمع'),
                onPressed: () {
                  ref
                      .read(recitationControllerProvider.notifier)
                      .play(surahId: ayah.surahId, ayah: ayah.number);
                  Navigator.pop(context);
                },
              ),
            ),
          ],
        ),
        _BookmarkEditor(ayah: ayah),
        Row(
          children: [
            Expanded(child: SectionHeader(source.nameAr)),
            IconButton(
              tooltip: 'تصغير خط التفسير',
              icon: const Icon(Icons.text_decrease),
              onPressed: () => _changeTafsirSize(ref, -1),
            ),
            IconButton(
              tooltip: 'تكبير خط التفسير',
              icon: const Icon(Icons.text_increase),
              onPressed: () => _changeTafsirSize(ref, 1),
            ),
          ],
        ),
        _TafsirSwitcher(selected: source),
        if (tafsir.value case (text: _, :final firstAyah, :final lastAyah)
            when firstAyah != lastAyah)
          Text(
            'تفسير الآيات من $firstAyah إلى $lastAyah'.toArabicDigits(),
            style: theme.textTheme.labelMedium,
          ),
        Text(
          tafsir.value?.text ??
              (tafsir.isLoading ? '' : 'لم يُضف التفسير إلى التطبيق بعد.'),
          style: theme.textTheme.bodyLarge!.copyWith(
            fontSize: settings.tafsirFontSize,
            height: 1.9,
          ),
        ),
      ],
    );
  }

  static void _changeTafsirSize(WidgetRef ref, int by) {
    final size = ref.read(mushafSettingsControllerProvider).tafsirFontSize;
    ref
        .read(mushafSettingsControllerProvider.notifier)
        .setTafsirFontSize((size + by).clamp(13, 30));
  }
}

/// The tafsirs on this phone, and the way to more of them.
class _TafsirSwitcher extends ConsumerWidget {
  const _TafsirSwitcher({required this.selected});

  final TafsirSource selected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sources = ref.watch(tafsirSourcesProvider).value ?? const [];
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.xs,
      children: [
        // One tafsir is nothing to choose from.
        if (sources.length > 1)
          for (final source in sources)
            ChoiceChip(
              // «الميسر», «السعدي»: the title above has the whole name.
              label: Text(
                source.nameAr.replaceFirst(RegExp('^(ال)?تفسير '), ''),
              ),
              showCheckmark: false,
              selected: source.id == selected.id,
              onSelected: (_) => ref
                  .read(tafsirPacksControllerProvider.notifier)
                  .choose(source),
            ),
        ActionChip(
          avatar: const Icon(Icons.library_add_outlined),
          label: const Text('تفاسير أخرى'),
          onPressed: () {
            Navigator.pop(context);
            GoRouter.of(context).go(AppRoutes.tafsirPacks);
          },
        ),
      ],
    );
  }
}

class _BookmarkEditor extends ConsumerStatefulWidget {
  const _BookmarkEditor({required this.ayah});

  final Ayah ayah;

  @override
  ConsumerState<_BookmarkEditor> createState() => _BookmarkEditorState();
}

class _BookmarkEditorState extends ConsumerState<_BookmarkEditor> {
  final TextEditingController _note = TextEditingController();
  bool _hasLoadedNote = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _save(BookmarkTag tag) {
    final note = _note.text.trim();
    return ref
        .read(quranRepositoryProvider)
        .saveBookmark(widget.ayah, tag: tag, note: note.isEmpty ? null : note);
  }

  @override
  Widget build(BuildContext context) {
    final bookmark = ref
        .watch(ayahBookmarksProvider)
        .value
        ?.where((b) => b.ayahId == widget.ayah.id)
        .firstOrNull;
    if (bookmark != null && !_hasLoadedNote) {
      _hasLoadedNote = true;
      _note.text = bookmark.note ?? '';
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('علامة مرجعية'),
          value: bookmark != null,
          onChanged: (isOn) => isOn
              ? _save(BookmarkTag.gold)
              : ref.read(quranRepositoryProvider).removeBookmark(bookmark!.id),
        ),
        if (bookmark != null) ...[
          Wrap(
            spacing: AppSpacing.sm,
            children: [
              for (final tag in BookmarkTag.values)
                ChoiceChip(
                  avatar: CircleAvatar(backgroundColor: tag.color),
                  label: Text(tag.labelAr),
                  showCheckmark: false,
                  selected: bookmark.tag == tag,
                  onSelected: (_) => _save(tag),
                ),
            ],
          ),
          TextField(
            controller: _note,
            maxLength: 200,
            minLines: 1,
            maxLines: 3,
            decoration: const InputDecoration(
              hintText: 'ملاحظة (اختياري)',
              counterText: '',
            ),
            onChanged: (_) => _save(bookmark.tag),
          ),
        ],
      ],
    );
  }
}
