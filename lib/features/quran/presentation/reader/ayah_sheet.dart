import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/constants/app_enums.dart';
import 'package:sakina/core/constants/quran_ref.dart';
import 'package:sakina/core/services/audio_service_contract.dart';
import 'package:sakina/core/theme/app_tokens.dart';
import 'package:sakina/core/theme/app_typography.dart';
import 'package:sakina/core/theme/bookmark_colors.dart';
import 'package:sakina/core/utils/arabic_digits.dart';
import 'package:sakina/features/quran/application/mushaf_settings_controller.dart';
import 'package:sakina/features/quran/application/quran_providers.dart';
import 'package:sakina/features/quran/domain/quran_models.dart';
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
    final audio = ref.watch(audioServiceProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        Text(
          ayah.textWithNumber,
          style: AppTypography.quran(
            fontSize: settings.fontSize,
            color: theme.colorScheme.onSurface,
          ),
        ),
        Wrap(
          children: [
            IconButton(
              tooltip: 'نسخ الآية والتفسير',
              icon: const Icon(Icons.copy_outlined),
              onPressed: () => copyText(
                context,
                ref,
                [
                  ayah.textWithNumber,
                  _source,
                  if (tafsir.value case final text?) 'التفسير الميسر: $text',
                ].join('\n'),
              ),
            ),
            IconButton(
              tooltip: 'مشاركة كبطاقة صورة',
              icon: const Icon(Icons.image_outlined),
              onPressed: () => showShareCard(
                context,
                ShareCardContent(
                  text: ayah.textWithNumber,
                  caption: _source,
                  isQuran: true,
                ),
              ),
            ),
            IconButton(
              tooltip: audio == null ? 'التلاوة (قريبًا)' : 'تشغيل التلاوة',
              icon: const Icon(Icons.play_arrow_outlined),
              onPressed: audio == null
                  ? null
                  : () => audio.player.play(
                      RecitationRequest(
                        reciterId: audio.defaultReciterId,
                        passage: QuranRef(
                          surahId: ayah.surahId,
                          startAyah: ayah.number,
                          endAyah: ayah.number,
                        ),
                        title: _source,
                      ),
                    ),
            ),
          ],
        ),
        _BookmarkEditor(ayah: ayah),
        Row(
          children: [
            const Expanded(child: SectionHeader('التفسير الميسر')),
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
        Text(
          tafsir.value ??
              (tafsir.isLoading ? '' : 'لم يُضف التفسير إلى التطبيق بعد.'),
          style: theme.textTheme.bodyLarge!.copyWith(
            fontSize: settings.tafsirFontSize,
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
