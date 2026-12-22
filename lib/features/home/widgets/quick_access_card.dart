import 'package:flutter/material.dart';
import 'package:pantry_quest/features/home/widgets/quick_access_item.dart';

class QuickAccessCard extends StatelessWidget {
  const QuickAccessCard({super.key});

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
                onTap: () {},
              ),
              QuickAccessItem(
                icon: Icons.restaurant,
                label: "Recipes",
                onTap: () {},
              ),
              QuickAccessItem(
                icon: Icons.shopping_cart,
                label: "Shopping",
                onTap: () {},
              ),
          ],
        ),
      ),
    );
  }
}
