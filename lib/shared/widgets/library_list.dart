import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/theme/app_tokens.dart';

/// A filter bar that scrolls away above a lazy list of cards.
class LibraryList extends StatelessWidget {
  const LibraryList({
    required this.filterBar,
    required this.itemCount,
    required this.itemBuilder,
    this.header,
    this.emptyState,
    super.key,
  });

  final Widget filterBar;

  /// Shown above the filter bar.
  final Widget? header;
  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;

  /// Shown when there are no items.
  final Widget? emptyState;

  @override
  Widget build(BuildContext context) {
    final leading = [?header, filterBar, if (itemCount == 0) ?emptyState];
    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.md),
      itemCount: leading.length + itemCount,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
      itemBuilder: (context, index) => index < leading.length
          ? leading[index]
          : itemBuilder(context, index - leading.length),
    );
  }
}
