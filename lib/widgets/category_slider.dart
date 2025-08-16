import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/category_provider.dart';
import '../providers/poi_provider.dart';
import '../models/category.dart';

class CategorySlider extends StatelessWidget {
  const CategorySlider({super.key});

  @override
  Widget build(BuildContext context) {
    final categoryProvider = Provider.of<CategoryProvider>(context);
    final poiProvider = Provider.of<POIProvider>(context);

    final List<Category> allCategories = categoryProvider.categories;
    final selectedId = poiProvider.pois.isNotEmpty
        ? poiProvider.pois.first.categoryId
        : null;

    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        children: [
          _buildChip(
            context,
            label: "All",
            isSelected: selectedId == null,
            onTap: () {
              poiProvider.selectCategoryById(null);
            },
          ),
          ...allCategories.map((category) {
            final isSelected = selectedId == category.id;
            return _buildChip(
              context,
              label: category.name,
              isSelected: isSelected,
              onTap: () => poiProvider.selectCategoryById(category.id),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildChip(
    BuildContext context, {
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (_) => onTap(),
        selectedColor: Colors.blue,
        backgroundColor: Colors.grey[200],
        labelStyle: TextStyle(
          color: isSelected ? Colors.white : Colors.black87,
        ),
      ),
    );
  }
}
