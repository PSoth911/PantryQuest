import 'package:flutter/material.dart';
import 'package:pantry_quest/features/inventory/screens/inventory_add_screen.dart';
import 'package:pantry_quest/features/inventory/widgets/inventory_card.dart';
import 'package:pantry_quest/model/ingredient_category.dart';
import 'package:pantry_quest/model/pantryItem.dart';
import 'package:pantry_quest/service/pantry_service.dart';
import 'package:pantry_quest/shared/widgets/app_button.dart';
import 'package:pantry_quest/shared/widgets/app_page_header.dart';

class InventoryScreen extends StatefulWidget {
  final PantryService pantryService;
  const InventoryScreen({super.key, required this.pantryService});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  final List<String> _categories = [
    'All',
    'Dairy & Eggs',
    'Vegetables',
    'Meat & Seafood',
    'Grains & Noodles',
    'Fruits',
    'More',
  ];

  String _selectedCategory = 'All';

  List<PantryItem> _getItemsByCAtegory() {
    final allItems = widget.pantryService.getAllItems();
    final List<PantryItem> items = switch (_selectedCategory) {
      "All" => allItems.toList(),
      "Dairy & Eggs" =>
        allItems
            .where((item) => item.category == IngredientCategory.dairy)
            .toList(),
      "Vegetables" =>
        allItems
            .where((item) => item.category == IngredientCategory.vegetables)
            .toList(),
      "Meat & Seafood" =>
        allItems
            .where(
              (item) =>
                  item.category == IngredientCategory.seafood ||
                  item.category == IngredientCategory.meat,
            )
            .toList(),
      "Grains & Noodles" =>
        allItems
            .where((item) => item.category == IngredientCategory.grains)
            .toList(),
      "Fruits" =>
        allItems
            .where((item) => item.category == IngredientCategory.fruits)
            .toList(),
      "More" =>
        allItems
            .where(
              (item) =>
                  item.category == IngredientCategory.spices ||
                  item.category == IngredientCategory.other,
            )
            .toList(),
      _ => [],
    };

    return items;
  }

  Future<void> _onAdd(BuildContext context) async {
    final newItem = await Navigator.push<PantryItem>(
      context,
      MaterialPageRoute(builder: (context) => const InventoryAddScreen()),
    );
    if (newItem != null) {
      setState(() {
        widget.pantryService.addItem(newItem);
      });
    }
  }

  Future<void> _onEdit(BuildContext context, PantryItem item) async {
    final updatedItem = await Navigator.push<PantryItem>(
      context,
      MaterialPageRoute(
        builder: (context) => InventoryAddScreen(initialItem: item),
      ),
    );
    if (updatedItem != null) {
      setState(() {
        widget.pantryService.updateItem(updatedItem);
      });
    }
  }

  Future<void> _onDelete(BuildContext context, PantryItem item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete item'),
        content: Text('Are you sure you want to delete "${item.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red.shade600),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      setState(() {
        widget.pantryService.deleteItem(item.id);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = _getItemsByCAtegory();
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.only(left: 20, right: 20, top: 25),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppPageHeader(title: "Inventory"),
            const SizedBox(height: 30),

            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _categories.map((category) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: AppButton(
                      label: category,
                      compact: true,
                      variant: _selectedCategory == category
                          ? AppButtonVariant.primary
                          : AppButtonVariant.outlined,
                      onPressed: () {
                        setState(() {
                          _selectedCategory = category;
                        });
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 30),
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: SizedBox(
                  width: 36,
                  height: 36,
                  child: OutlinedButton(
                    onPressed: () => _onAdd(context),
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.zero,
                      foregroundColor: Colors.black,
                      side: BorderSide(color: Colors.grey.shade500),
                      shape: const CircleBorder(),
                    ),
                    child: const Icon(Icons.add, size: 18),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 30),

            Expanded(
              child: ListView.builder(
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final item = items[index];

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: InventoryCard(
                      pantryItem: item,
                      onEdit: () => _onEdit(context, item),
                      onDelete: () => _onDelete(context, item),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
