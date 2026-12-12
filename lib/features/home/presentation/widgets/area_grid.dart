import 'package:flutter/material.dart';

import '../../../curriculum/domain/entities/catalog.dart';
import 'area_card.dart';

class AreaGrid extends StatelessWidget {
  const AreaGrid({
    super.key,
    required this.categories,
    required this.onCategorySelected,
  });

  final List<CatalogCategory> categories;
  final ValueChanged<CatalogCategory> onCategorySelected;

  @override
  Widget build(BuildContext context) => GridView.builder(
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: 2,
      crossAxisSpacing: 9,
      mainAxisSpacing: 9,
      mainAxisExtent: 94,
    ),
    itemCount: categories.length,
    itemBuilder: (context, index) {
      final category = categories[index];
      return AreaCard(
        label: category.name,
        color: category.color,
        icon: category.icon,
        onTap: () => onCategorySelected(category),
      );
    },
  );
}
