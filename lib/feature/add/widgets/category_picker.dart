import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/daos.dart';
import '../../../core/providers.dart';

class CategoryPicker extends ConsumerWidget {
  final String type;
  final int? selectedId;
  final int? suggestedId;
  final ValueChanged<int> onSelected;

  const CategoryPicker({
    super.key,
    required this.type,
    required this.selectedId,
    this.suggestedId,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = type == 'expense'
        ? expenseCategoriesProvider
        : incomeCategoriesProvider;

    final categoriesAsync = ref.watch(provider);

    return categoriesAsync.when(
      data: (categories) {
        if (categories.isEmpty) {
          return const Center(child: Text('暂无分类'));
        }
        return GridView.builder(
          shrinkWrap: true,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 0.85,
          ),
          itemCount: categories.length,
          itemBuilder: (context, index) {
            final cat = categories[index];
            final isSelected = cat.id == selectedId;
            final isSuggested = !isSelected && cat.id == suggestedId;
            return _CategoryItem(
              category: cat,
              isSelected: isSelected,
              isSuggested: isSuggested,
              onTap: () => onSelected(cat.id),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('加载失败: $e')),
    );
  }
}

class _CategoryItem extends StatelessWidget {
  final CategoryData category;
  final bool isSelected;
  final bool isSuggested;
  final VoidCallback onTap;

  const _CategoryItem({
    required this.category,
    required this.isSelected,
    required this.isSuggested,
    required this.onTap,
  });

  Color _parseColor(String hex) {
    hex = hex.replaceAll('#', '');
    if (hex.length == 6) hex = 'FF$hex';
    return Color(int.parse(hex, radix: 16));
  }

  @override
  Widget build(BuildContext context) {
    final color = _parseColor(category.color);
    final highlightColor = isSuggested
        ? Theme.of(context).colorScheme.primary
        : color;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: isSelected
              ? color.withAlpha(25)
              : isSuggested
                  ? Theme.of(context)
                      .colorScheme
                      .primaryContainer
                      .withAlpha(50)
                  : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? color
                : isSuggested
                    ? Theme.of(context).colorScheme.primary.withAlpha(180)
                    : Colors.grey.shade200,
            width: isSelected || isSuggested ? 2 : 1,
          ),
          boxShadow: isSuggested
              ? [
                  BoxShadow(
                    color: Theme.of(context)
                        .colorScheme
                        .primary
                        .withAlpha(30),
                    blurRadius: 8,
                    spreadRadius: 1,
                  ),
                ]
              : null,
        ),
        child: Stack(
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  category.icon,
                  style: TextStyle(
                      fontSize: isSelected || isSuggested ? 30 : 26),
                ),
                const SizedBox(height: 6),
                Text(
                  category.name,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight:
                        isSelected || isSuggested ? FontWeight.bold : FontWeight.normal,
                    color: isSelected
                        ? color
                        : isSuggested
                            ? Theme.of(context).colorScheme.primary
                            : Colors.grey.shade700,
                  ),
                ),
              ],
            ),
            if (isSuggested)
              Positioned(
                top: 4,
                right: 4,
                child: Icon(
                  Icons.auto_awesome,
                  size: 12,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
