import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/theme/app_tokens.dart';
import 'package:sakina/core/theme/appearance_controllers.dart';
import 'package:sakina/shared/widgets/app_bottom_sheet.dart';

/// App bar action that opens the text size slider of the reading screens.
class ReadingFontButton extends StatelessWidget {
  const ReadingFontButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'حجم الخط',
      icon: const Icon(Icons.format_size),
      onPressed: () => showAppBottomSheet<void>(
        context,
        title: 'حجم الخط',
        builder: (_) => const _FontSizeSlider(),
      ),
    );
  }
}

class _FontSizeSlider extends ConsumerWidget {
  const _FontSizeSlider();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final size = ref.watch(readingFontSizeControllerProvider);
    return Column(
      children: [
        Text(
          'سبحان الله وبحمده',
          style: Theme.of(context).textTheme.bodyLarge!
              .copyWith(fontSize: size),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.md),
        Slider(
          value: size,
          min: ReadingFontSizeController.min,
          max: ReadingFontSizeController.max,
          divisions: 9,
          onChanged: ref
              .read(readingFontSizeControllerProvider.notifier)
              .select,
        ),
      ],
    );
  }
}
