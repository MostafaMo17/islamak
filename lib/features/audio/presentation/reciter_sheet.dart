import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/features/audio/application/audio_providers.dart';
import 'package:sakina/features/audio/application/recitation_controller.dart';
import 'package:sakina/shared/widgets/app_bottom_sheet.dart';

Future<void> showReciterSheet(BuildContext context) => showAppBottomSheet<void>(
  context,
  title: 'اختر القارئ',
  builder: (_) => const _ReciterList(),
);

class _ReciterList extends ConsumerWidget {
  const _ReciterList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reciters = ref.watch(recitersProvider).value ?? const [];
    final selected = ref.watch(reciterProvider).value;
    final scheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        for (final reciter in reciters)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(reciter.nameAr),
            subtitle: Text('${reciter.styleAr}، حفص عن عاصم'),
            trailing: reciter.id == selected?.id
                ? Icon(Icons.check, color: scheme.primary)
                : null,
            onTap: () {
              ref
                  .read(recitationControllerProvider.notifier)
                  .changeReciter(reciter);
              Navigator.pop(context);
            },
          ),
        Text(
          'التلاوات من موقع mp3quran.net. تُسمع عبر الإنترنت، أو دون اتصال بعد '
          'تحميل السورة.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
