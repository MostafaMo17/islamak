import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/theme/app_tokens.dart';

/// What the user is looking for in a library screen.
final class LibraryFilter {
  const LibraryFilter({
    this.query = '',
    this.category,
    this.favoritesOnly = false,
  });

  final String query;

  /// `null` shows every category.
  final String? category;
  final bool favoritesOnly;
}

/// Search field over one row of chips: all, favourites, then each category.
class LibraryFilterBar extends StatelessWidget {
  const LibraryFilterBar({
    required this.filter,
    required this.categories,
    required this.hintText,
    required this.onChanged,
    super.key,
  });

  final LibraryFilter filter;
  final List<String> categories;
  final String hintText;
  final ValueChanged<LibraryFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    Widget chip(
      String label, {
      required bool isSelected,
      String? category,
      bool favorites = false,
    }) {
      return Padding(
        padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
        child: ChoiceChip(
          label: Text(label),
          selected: isSelected,
          showCheckmark: false,
          onSelected: (_) => onChanged(
            LibraryFilter(
              query: filter.query,
              category: category,
              favoritesOnly: favorites,
            ),
          ),
        ),
      );
    }

    return Column(
      children: [
        TextField(
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: hintText,
            prefixIcon: const Icon(Icons.search),
          ),
          onChanged: (query) => onChanged(
            LibraryFilter(
              query: query,
              category: filter.category,
              favoritesOnly: filter.favoritesOnly,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              chip(
                'الكل',
                isSelected: filter.category == null && !filter.favoritesOnly,
              ),
              chip(
                'المفضلة',
                isSelected: filter.favoritesOnly,
                favorites: true,
              ),
              for (final category in categories)
                chip(
                  category,
                  isSelected: filter.category == category,
                  category: category,
                ),
            ],
          ),
        ),
      ],
    );
  }
}
