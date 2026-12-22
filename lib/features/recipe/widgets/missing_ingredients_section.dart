import 'package:flutter/material.dart';
import 'package:pantry_quest/features/recipe/widgets/ingredients_section.dart';
import 'package:pantry_quest/model/recipeIngredient.dart';

class MissingIngredientsSection extends StatelessWidget {
  final List<RecipeIngredient> missingIngredients;
  final String title;
  final String emptyText;

  const MissingIngredientsSection({
    super.key,
    required this.missingIngredients,
    this.title = 'Missing Ingredient',
    this.emptyText = 'No missing ingredients.',
  });

  @override
  Widget build(BuildContext context) {
    return IngredientsSection(
      title: title,
      ingredients: missingIngredients,
      emptyText: emptyText,
      isMissing: true,
    );
  }
}