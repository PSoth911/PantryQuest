import 'package:flutter/material.dart';
import 'package:pantry_quest/features/expired/screens/expired_screen.dart';
import 'package:pantry_quest/features/home/screens/home_screen.dart';
import 'package:pantry_quest/features/inventory/screens/inventory_screen.dart';
import 'package:pantry_quest/features/profile/screens/profile_screen.dart';
import 'package:pantry_quest/features/recipe/screens/recipe_edit_screen.dart';
import 'package:pantry_quest/features/recipe/screens/recipe_screen.dart';
import 'package:pantry_quest/features/record/screens/record_screen.dart';
import 'package:pantry_quest/service/cooking_record_service.dart';
import 'package:pantry_quest/service/cooking_service.dart';
import 'package:pantry_quest/service/pantry_service.dart';
import 'package:pantry_quest/service/recipe_service.dart';
import 'package:pantry_quest/shared/widgets/app_bottom_navigation.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  final RecipeService _recipeService = RecipeService();
  final PantryService _pantryService = PantryService();
  final CookingRecordService _cookingRecordService = CookingRecordService();

  @override
  Widget build(BuildContext context) {
    final cookingService = CookingService(
      pantryService: _pantryService,
      recipeService: _recipeService,
      recordService: _cookingRecordService,
    );

    final List<Widget> screens = [
      HomeScreen(
        cookingRecordService: _cookingRecordService,
        pantryService: _pantryService,
        recipeService: _recipeService,
        onOpenProfile: () async {
          await Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (routeContext) => ProfileScreen(
                cookingRecordService: _cookingRecordService,
                pantryService: _pantryService,
                recipeService: _recipeService,
                onEditPressed: () {
                  ScaffoldMessenger.of(routeContext).showSnackBar(
                    const SnackBar(
                      content: Text('Profile editing is not available yet.'),
                    ),
                  );
                },
              ),
            ),
          );
          if (mounted) {
            setState(() {});
          }
        },
      ),
      const InventoryScreen(),
      const ExpiredScreen(),
      RecipeScreen(
        recipeService: _recipeService,
        pantryService: _pantryService,
        cookingService: cookingService,
        addBuilder: (context) =>
            RecipeEditScreen(recipeService: _recipeService),
        editBuilder: (context, recipe) => RecipeEditScreen(
          recipeService: _recipeService,
          initialRecipe: recipe,
        ),
      ),
      const RecordScreen(),
    ];

    return Scaffold(
      body: SafeArea(
        child: IndexedStack(index: _currentIndex, children: screens),
      ),
      bottomNavigationBar: AppBottomNavigation(
        currentIndex: _currentIndex,
        onTap: (index) {
          debugPrint('Tapped index: $index');
          debugPrint('Total screens: ${screens.length}');

          if (index >= 0 && index < screens.length) {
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
