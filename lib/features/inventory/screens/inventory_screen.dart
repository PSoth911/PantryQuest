import 'package:flutter/material.dart';
import 'package:pantry_quest/shared/widgets/app_page_header.dart';
import 'package:pantry_quest/shared/widgets/empty_state.dart';

class InventoryScreen extends StatelessWidget {
  const InventoryScreen({super.key});

  void _onAdd(BuildContext context) {
    showModalBottomSheet(
      isScrollControlled: true,
      context: context,
      builder: (context) {
        return const SizedBox(
          child: Center(child: Text('Add Inventory Item')),
        );
      },
    );

    print("on add");
  }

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

            Expanded(
              child: EmptyState(
                icon: Icons.inventory_2_outlined,
                title: 'Welcome to PantryQuest',
                message: 'This is Inventory Screen!',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
