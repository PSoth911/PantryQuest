import 'package:flutter/material.dart';
import 'package:pantry_quest/features/profile/widgets/profile_header_section.dart';
import 'package:pantry_quest/features/profile/widgets/profile_stats_section.dart';
import 'package:pantry_quest/service/cooking_record_service.dart';
import 'package:pantry_quest/service/pantry_service.dart';
import 'package:pantry_quest/service/recipe_service.dart';
import 'package:pantry_quest/shared/widgets/app_bottom_navigation.dart';
import 'package:pantry_quest/shared/widgets/async_state_view.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    this.cookingRecordService,
    this.pantryService,
    this.recipeService,
    this.userName = 'User Name',
    this.avatarPath,
    this.onEditPressed,
    this.onRetry,
    this.isLoading = false,
    this.errorMessage,
    this.showEmptyStateWhenAllZero = false,
    this.currentNavIndex = 0,
    this.onNavTap,
  });

  final CookingRecordService? cookingRecordService;
  final PantryService? pantryService;
  final RecipeService? recipeService;
  final String userName;
  final String? avatarPath;
  final VoidCallback? onEditPressed;
  final VoidCallback? onRetry;
  final bool isLoading;
  final String? errorMessage;
  final bool showEmptyStateWhenAllZero;
  final int currentNavIndex;
  final ValueChanged<int>? onNavTap;

  @override
  Widget build(BuildContext context) {
    final cookedMealCount =
        cookingRecordService?.getAllCookingRecords().length ?? 0;
    final totalItemsCount = pantryService?.getAllItems().length ?? 0;
    final totalRecipeCount = recipeService?.getAllRecipes().length ?? 0;

    final isAllZero =
        cookedMealCount == 0 && totalItemsCount == 0 && totalRecipeCount == 0;

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text('Profile'),
        actions: [
          TextButton(
            key: const Key('profile_edit_button'),
            onPressed: onEditPressed,
            child: const Text('Edit'),
          ),
        ],
      ),
      body: SafeArea(
        child: AsyncStateView(
          isLoading: isLoading,
          errorMessage: errorMessage,
          onRetry: onRetry,
          isEmpty:
              !isLoading &&
              errorMessage == null &&
              showEmptyStateWhenAllZero &&
              isAllZero,
          emptyIcon: Icons.person_outline,
          emptyTitle: 'No activity yet',
          emptyMessage:
              'Start adding pantry items, recipes, or cooking records.',
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: Column(
              children: [
                ProfileHeaderSection(
                  userName: userName,
                  avatarPath: avatarPath,
                ),
                const SizedBox(height: 36),
                ProfileStatsSection(
                  cookedMealCount: cookedMealCount,
                  totalItemsCount: totalItemsCount,
                  totalRecipeCount: totalRecipeCount,
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: onNavTap == null
          ? null
          : AppBottomNavigation(
              currentIndex: currentNavIndex,
              onTap: onNavTap!,
            ),
    );
  }
}
