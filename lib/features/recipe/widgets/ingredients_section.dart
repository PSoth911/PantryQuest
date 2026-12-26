import 'package:flutter/material.dart';
import 'package:pantry_quest/features/recipe/widgets/ingredient_tile.dart';
import 'package:pantry_quest/model/recipeIngredient.dart';

class IngredientsSection extends StatelessWidget {
  final String title;
  final List<RecipeIngredient> ingredients;
  final String emptyText;
  final double Function(RecipeIngredient ingredient)? quantityOf;
  final bool isMissing;

  const IngredientsSection({
    super.key,
    required this.title,
    required this.ingredients,
    required this.emptyText,
    this.quantityOf,
    this.isMissing = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 6),
        if (ingredients.isEmpty)
          Text(
            emptyText,
            style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
          )
        else
          for (final ingredient in ingredients)
            IngredientTile(
              ingredientName: ingredient.ingredientName,
              quantity: quantityOf?.call(ingredient) ??
                  ingredient.requiredQuantity,
              unit: ingredient.unit.name,
              isMissing: isMissing,
            ),
      ],
    );
  }
}