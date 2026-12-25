import 'package:flutter/material.dart';
import 'package:pantry_quest/features/inventory/widgets/inventory_card.dart';
import 'package:pantry_quest/shared/widgets/app_button.dart';
import 'package:pantry_quest/shared/widgets/app_page_header.dart';
import 'package:pantry_quest/shared/widgets/empty_state.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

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
  void _onAdd(BuildContext context) {
    showModalBottomSheet(
      isScrollControlled: true,
      context: context,
      builder: (context) {
        return const SizedBox(child: Center(child: Text('Add Inventory Item')));
      },
    );

    print("on add");
  }

  String _selectedCategory = 'All';

  @override
  Widget build(BuildContext context) {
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

            InventoryCard(),
            const SizedBox(height: 10),
            InventoryCard(),
          ],
        ),
      ),
    );
  }
}
