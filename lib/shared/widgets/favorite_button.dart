import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/services/haptics_service.dart';

class FavoriteButton extends ConsumerWidget {
  const FavoriteButton({
    required this.isFavorite,
    required this.onChanged,
    super.key,
  });

  final bool isFavorite;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    return IconButton(
      tooltip: isFavorite ? 'إزالة من المفضلة' : 'إضافة إلى المفضلة',
      color: isFavorite ? scheme.tertiary : scheme.onSurfaceVariant,
      icon: Icon(isFavorite ? Icons.bookmark : Icons.bookmark_outline),
      onPressed: () {
        ref.read(hapticsServiceProvider).light();
        onChanged(!isFavorite);
      },
    );
  }
}
