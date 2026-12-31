import 'package:material_ui/material_ui.dart';

import '../models/document_category.dart';

/// Horizontal scrollable category filter chips for the Vault screen.
class VaultFilterBar extends StatelessWidget {
  const VaultFilterBar({
    super.key,
    required this.selectedCategory,
    required this.onSelectCategory,
  });

  final DocumentCategory? selectedCategory;
  final ValueChanged<DocumentCategory?> onSelectCategory;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: const Text('All'),
              selected: selectedCategory == null,
              onSelected: (_) => onSelectCategory(null),
            ),
          ),
          for (final category in DocumentCategory.values)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                avatar: Icon(
                  category.icon,
                  size: 16,
                  color: selectedCategory == category
                      ? Theme.of(context).colorScheme.primary
                      : category.accentColor,
                ),
                label: Text(category.label),
                selected: selectedCategory == category,
                onSelected: (_) => onSelectCategory(category),
              ),
            ),
        ],
      ),
    );
  }
}
