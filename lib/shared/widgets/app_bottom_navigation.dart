import 'package:flutter/material.dart';

class AppBottomNavigation extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const AppBottomNavigation({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  static const List<IconData> _icons = [
    Icons.home_outlined,
    Icons.inventory_2_outlined,
    Icons.calendar_month_outlined,
    Icons.soup_kitchen_outlined,
    Icons.receipt_rounded,
  ];

  static const List<String> _labels = [
    'Home',
    'Inventory',
    'Expired',
    'Recipe',
    'Record',
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 16,
      ),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade500),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        children: List.generate(5, (index) {
          final isSelected = currentIndex == index;

          return Expanded(
            child: GestureDetector(
              onTap: () => onTap(index),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  
                  border: isSelected
                      ? Border.all(color: Colors.grey.shade400)
                      : null,
                  borderRadius: BorderRadius.circular(35),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _icons[index],
                      size: 25,
                      color: isSelected
                          ? Colors.blue
                          : Colors.black,
                    ),
                    
                    Text(
                      _labels[index],
                      style: TextStyle(
                        fontSize: 8,
                        color: isSelected
                            ? Colors.blue
                            : Colors.black,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
