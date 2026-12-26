import 'package:flutter/material.dart';
import 'package:pantry_quest/features/home/widgets/quick_access_item.dart';

class QuickAccessCard extends StatelessWidget {
  final VoidCallback onAddItem;
  final VoidCallback onRecipes;
  final VoidCallback onExpired;
  const QuickAccessCard({super.key,required this.onAddItem,required this.onRecipes,required this.onExpired});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity, 
      height: 150,         
      child: Card(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadiusGeometry.circular(20),
          side: BorderSide(
            color: Colors.grey.shade400,
            width: 1
          )
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
              QuickAccessItem(
                icon: Icons.add,
                label: "Add Item",
                onTap: onAddItem,
              ),
              QuickAccessItem(
                icon: Icons.restaurant,
                label: "Recipes",
                onTap: onRecipes,
              ),
              QuickAccessItem(
                icon: Icons.calendar_month_outlined,
                label: "Expired",
                onTap: onExpired,
              ),
          ],
        ),
      ),
    );
  }
}
