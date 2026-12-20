import 'dart:async';

import 'package:flutter/material.dart';
import 'package:pantry_quest/features/recipe/widgets/ingredients_section.dart';
import 'package:pantry_quest/features/recipe/widgets/missing_ingredients_section.dart';
import 'package:pantry_quest/features/recipe/widgets/recipe_action_bar.dart';
import 'package:pantry_quest/features/recipe/widgets/recipe_detail_card.dart';
import 'package:pantry_quest/model/recipe.dart';
import 'package:pantry_quest/model/recipeIngredient.dart';
import 'package:pantry_quest/service/cooking_service.dart';
import 'package:pantry_quest/service/pantry_service.dart';
import 'package:pantry_quest/service/recipe_service.dart';
import 'package:pantry_quest/shared/widgets/app_bottom_navigation.dart';
import 'package:pantry_quest/shared/widgets/app_header_bar.dart';
import 'package:pantry_quest/shared/widgets/async_state_view.dart';

class RecipeDetailScreen extends StatefulWidget {
  final String recipeId;
  final RecipeService recipeService;
  final PantryService pantryService;
  final CookingService? cookingService;
  final Widget Function(BuildContext context, Recipe recipe)? editBuilder;
  final VoidCallback? onCooked;
  final int currentNavIndex;
  final ValueChanged<int>? onNavTap;

  const RecipeDetailScreen({
    super.key,
    required this.recipeId,
    required this.recipeService,
    required this.pantryService,
    this.cookingService,
    this.editBuilder,
    this.onCooked,
    this.currentNavIndex = 3,
    this.onNavTap,
  });

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  bool _isLoading = true;
  bool _isCooking = false;
  String? _errorMessage;
  Recipe? _recipe;
  List<RecipeIngredient> _ingredients = const [];
  bool _isAvailable = false;
  List<RecipeIngredient> _missing = const [];

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }
    // Yield before reading the synchronous services so the loading state can
    // render and be observed instead of flipping within the same frame.
    await Future<void>.delayed(Duration.zero);
    if (!mounted) return;
    try {
      final recipe = widget.recipeService.getRecipeById(widget.recipeId);
      final ingredients = recipe == null
          ? const <RecipeIngredient>[]
          : _aggregateIngredients(recipe.ingredients);
      final isAvailable = recipe != null &&
          widget.recipeService.isRecipeAvailable(recipe, widget.pantryService);
      final missing = recipe == null
          ? const <RecipeIngredient>[]
          : widget.recipeService.getMissingIngredients(
              recipe,
              widget.pantryService,
            );
      if (!mounted) return;
      setState(() {
        _recipe = recipe;
        _ingredients = ingredients;
        _isAvailable = isAvailable;
        _missing = missing;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _recipe = null;
        _ingredients = const [];
        _missing = const [];
        _isAvailable = false;
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  List<RecipeIngredient> _aggregateIngredients(
    List<RecipeIngredient> ingredients,
  ) {
    final aggregated = <RecipeIngredient>[];
    for (final ingredient in ingredients) {
      final existingIndex = aggregated.indexWhere(
        (existing) =>
            existing.ingredientName.toLowerCase() ==
                ingredient.ingredientName.toLowerCase() &&
            existing.unit == ingredient.unit,
      );
      if (existingIndex == -1) {
        aggregated.add(ingredient.copy());
      } else {
        aggregated[existingIndex].requiredQuantity +=
            ingredient.requiredQuantity;
      }
    }
    return List.unmodifiable(aggregated);
  }

  Future<void> _onEdit() async {
    final recipe = _recipe;
    if (recipe == null) return;
    if (widget.editBuilder == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Edit recipe screen coming in next step.')),
      );
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (ctx) => widget.editBuilder!(ctx, recipe)),
    );
    if (mounted) await _load();
  }

  Future<void> _onCook() async {
    final recipe = _recipe;
    if (recipe == null || !_isAvailable || _isCooking) return;
    final cookingService = widget.cookingService;
    if (cookingService == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cooking service is not available.')),
      );
      return;
    }
    setState(() => _isCooking = true);
    try {
      cookingService.recordMeal(
        recipeId: recipe.id,
        recordId: 'cook_${DateTime.now().millisecondsSinceEpoch}',
      );
      widget.onCooked?.call();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Cooked ${recipe.name}!')),
        );
      }
      await _load();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) setState(() => _isCooking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 20, 0),
              child: AppHeaderBar(
                leading: TextButton.icon(
                  key: const Key('recipe_detail_back_button'),
                  onPressed: () => Navigator.of(context).maybePop(),
                  style: TextButton.styleFrom(foregroundColor: Colors.black),
                  icon: const Icon(Icons.chevron_left),
                  label: const Text(
                    'Back',
                    style: TextStyle(fontSize: 15),
                  ),
                ),
                title: 'Recipe',
              ),
            ),
            Expanded(
              child: AsyncStateView(
                isLoading: _isLoading,
                errorMessage: _errorMessage,
                isEmpty: !_isLoading && _errorMessage == null && _recipe == null,
                emptyIcon: Icons.search_off_outlined,
                emptyTitle: 'Recipe Not Found',
                emptyMessage: 'This recipe does not exist or was removed.',
                onRetry: _load,
                emptyActionLabel: 'Back',
                onEmptyAction: () => Navigator.of(context).maybePop(),
                child: _recipe == null
                    ? const SizedBox.shrink()
                    : SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                        child: _buildDetailContent(_recipe!),
                      ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: AppBottomNavigation(
        currentIndex: widget.currentNavIndex,
        onTap: widget.onNavTap ?? (_) {},
      ),
    );
  }

  Widget _buildDetailContent(Recipe recipe) {
    final pantryService = widget.pantryService;

    return RecipeDetailCard(
      recipe: recipe,
      isAvailable: _isAvailable,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IngredientsSection(
            title: 'Ingredient',
            emptyText: 'No ingredients.',
            ingredients: _ingredients,
          ),
          const SizedBox(height: 12),
          IngredientsSection(
            title: 'Available',
            emptyText: 'None in pantry.',
            ingredients: _ingredients,
            quantityOf: (ingredient) => pantryService.getAvailableQuantity(
              ingredient.ingredientName,
              ingredient.unit,
            ),
          ),
          const SizedBox(height: 14),
          MissingIngredientsSection(missingIngredients: _missing),
          const SizedBox(height: 18),
          RecipeActionBar(
            onEdit: _onEdit,
            onCook: _onCook,
            isAvailable: _isAvailable,
            isCooking: _isCooking,
          ),
        ],
      ),
    );
  }
}