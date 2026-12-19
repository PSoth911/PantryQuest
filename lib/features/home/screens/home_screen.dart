import 'package:flutter/material.dart';
import 'package:pantry_quest/features/profile/screens/profile_screen.dart';
import 'package:pantry_quest/service/cooking_record_service.dart';
import 'package:pantry_quest/service/pantry_service.dart';
import 'package:pantry_quest/service/recipe_service.dart';
import 'package:pantry_quest/shared/widgets/empty_state.dart';
import 'package:pantry_quest/shared/widgets/app_header_bar.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.cookingRecordService,
    required this.pantryService,
    required this.recipeService,
    this.onOpenProfile,
  });

  final CookingRecordService cookingRecordService;
  final PantryService pantryService;
  final RecipeService recipeService;
  final VoidCallback? onOpenProfile;

  void _openProfile(BuildContext context) {
    if (onOpenProfile != null) {
      onOpenProfile!();
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (routeContext) => ProfileScreen(
          cookingRecordService: cookingRecordService,
          pantryService: pantryService,
          recipeService: recipeService,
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
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.only(left: 20, right: 20, top: 25),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppHeaderBar(
              title: 'Good Morning!',
              subtitle: 'Ready to organize your pantry?',
              trailing: CircleAvatar(
                child: IconButton(
                  key: const Key('home_profile_icon_button'),
                  icon: const Icon(Icons.person_outline),
                  tooltip: 'Profile',
                  onPressed: () => _openProfile(context),
                ),
              ),
            ),

            const SizedBox(height: 30),

            Expanded(
              child: EmptyState(
                icon: Icons.home_work_outlined,
                title: 'Welcome to PantryQuest',
                message: 'This is Home Screen!',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
