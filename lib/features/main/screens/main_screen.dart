import 'package:flutter/material.dart';
import 'package:pantry_quest/features/expired/screens/expired_screen.dart';
import 'package:pantry_quest/features/home/screens/home_screen.dart';
import 'package:pantry_quest/features/inventory/screens/inventory_screen.dart';
import 'package:pantry_quest/features/recipe/screens/recipe_screen.dart';
import 'package:pantry_quest/features/record/screens/record_screen.dart';

import 'package:pantry_quest/shared/widgets/app_bottom_navigation.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    HomeScreen(),
    InventoryScreen(),
    ExpiredScreen(),
    RecipeScreen(),
    RecordScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: IndexedStack(index: _currentIndex, children: _screens),
      ),
      bottomNavigationBar: AppBottomNavigation(
        currentIndex: _currentIndex,
        onTap: (index) {
          debugPrint('Tapped index: $index');
          debugPrint('Total screens: ${_screens.length}');

          if (index >= 0 && index < _screens.length) {
            setState(() {
              _currentIndex = index;
            });
          } else {
            debugPrint('ERROR: Invalid navigation index!');
          }
        },
      ),
    );
  }
}
