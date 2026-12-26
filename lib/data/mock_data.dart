import 'package:pantry_quest/model/cookingRecord.dart';
import 'package:pantry_quest/model/ingredient_category.dart';
import 'package:pantry_quest/model/pantryItem.dart';
import 'package:pantry_quest/model/recipe.dart';
import 'package:pantry_quest/model/recipeIngredient.dart';
import 'package:pantry_quest/model/unit.dart';
import 'package:pantry_quest/service/cooking_record_service.dart';
import 'package:pantry_quest/service/pantry_service.dart';
import 'package:pantry_quest/service/recipe_service.dart';

void seedMockData({
  required PantryService pantryService,
  required RecipeService recipeService,
  required CookingRecordService cookingRecordService,
}) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);

  final pantryItems = [
    
    PantryItem(
      id: 'p1',
      name: 'Eggs',
      quantity: 6,
      unit: Unit.piece,
      expiryDate: today.add(const Duration(days: 2)),
      category: IngredientCategory.dairy,
    ),
    PantryItem(
      id: 'p2',
      name: 'Chicken Breast',
      quantity: 300,
      unit: Unit.g,
      expiryDate: today.add(const Duration(days: 1)),
      category: IngredientCategory.meat,
    ),
    PantryItem(
      id: 'p3',
      name: 'Banana',
      quantity: 3,
      unit: Unit.piece,
      expiryDate: today.add(const Duration(days: 2)),
      category: IngredientCategory.fruits,
    ),

 
    PantryItem(
      id: 'p4',
      name: 'Chicken Breast', 
      quantity: 400,
      unit: Unit.g,
      expiryDate: today.add(const Duration(days: 6)),
      category: IngredientCategory.meat,
    ),
    PantryItem(
      id: 'p5',
      name: 'Garlic',
      quantity: 6,
      unit: Unit.clove,
      expiryDate: today.add(const Duration(days: 10)),
      category: IngredientCategory.vegetables,
    ),
    PantryItem(
      id: 'p6',
      name: 'Carrot',
      quantity: 2,
      unit: Unit.piece,
      expiryDate: today.add(const Duration(days: 7)),
      category: IngredientCategory.vegetables,
    ),
    PantryItem(
      id: 'p7',
      name: 'Instant Noodles',
      quantity: 3,
      unit: Unit.pack,
      expiryDate: today.add(const Duration(days: 60)),
      category: IngredientCategory.grains,
    ),

    
    PantryItem(
      id: 'p8',
      name: 'Rice',
      quantity: 500,
      unit: Unit.g,
      expiryDate: null,
      category: IngredientCategory.grains,
    ),
    PantryItem(
      id: 'p9',
      name: 'Soy Sauce',
      quantity: 250,
      unit: Unit.ml,
      expiryDate: null,
      category: IngredientCategory.spices,
    ),
    PantryItem(
      id: 'p10',
      name: 'Salt',
      quantity: 200,
      unit: Unit.g,
      expiryDate: null,
      category: IngredientCategory.spices,
    ),
    PantryItem(
      id: 'p11',
      name: 'Pasta',
      quantity: 500,
      unit: Unit.g,
      expiryDate: null,
      category: IngredientCategory.grains,
    ),

   
    PantryItem(
      id: 'p12',
      name: 'Milk',
      quantity: 1000,
      unit: Unit.ml,
      expiryDate: today.subtract(const Duration(days: 2)),
      category: IngredientCategory.dairy,
    ),
    PantryItem(
      id: 'p13',
      name: 'Tomato',
      quantity: 2,
      unit: Unit.piece,
      expiryDate: today.subtract(const Duration(days: 4)),
      category: IngredientCategory.vegetables,
    ),
  ];

  for (final item in pantryItems) {
    pantryService.addItem(item);
  }

  
  final recipes = [
 
    Recipe(
      id: 'r1',
      name: 'Egg Fried Rice',
      description: 'Quick 10-minute student classic with garlic and soy sauce.',
      imagePath: 'assets/images/egg_fried_rice.png',
      ingredients: [
        RecipeIngredient(
          ingredientName: 'Rice',
          requiredQuantity: 200,
          unit: Unit.g,
        ),
        RecipeIngredient(
          ingredientName: 'Eggs',
          requiredQuantity: 2,
          unit: Unit.piece,
        ),
        RecipeIngredient(
          ingredientName: 'Garlic',
          requiredQuantity: 2,
          unit: Unit.clove,
        ),
        RecipeIngredient(
          ingredientName: 'Soy Sauce',
          requiredQuantity: 15,
          unit: Unit.ml,
        ),
      ],
    ),
    
    Recipe(
      id: 'r2',
      name: 'Garlic Egg Noodles',
      description: 'Upgraded instant noodles with sautéed garlic and egg.',
      imagePath: 'assets/images/garlic_egg_noodles.png',
      ingredients: [
        RecipeIngredient(
          ingredientName: 'Instant Noodles',
          requiredQuantity: 1,
          unit: Unit.pack,
        ),
        RecipeIngredient(
          ingredientName: 'Eggs',
          requiredQuantity: 2,
          unit: Unit.piece,
        ),
        RecipeIngredient(
          ingredientName: 'Garlic',
          requiredQuantity: 2,
          unit: Unit.clove,
        ),
        RecipeIngredient(
          ingredientName: 'Soy Sauce',
          requiredQuantity: 15,
          unit: Unit.ml,
        ),
      ],
    ),
    
    Recipe(
      id: 'r3',
      name: 'Chicken Stir-Fry',
      description: 'Simple one-pan chicken and veggie stir-fry.',
      imagePath: 'assets/images/chicken_stir_fry.png',
      ingredients: [
        RecipeIngredient(
          ingredientName: 'Chicken Breast',
          requiredQuantity: 250,
          unit: Unit.g,
        ),
        RecipeIngredient(
          ingredientName: 'Carrot',
          requiredQuantity: 1,
          unit: Unit.piece,
        ),
        RecipeIngredient(
          ingredientName: 'Broccoli',
          requiredQuantity: 150,
          unit: Unit.g,
        ),
        RecipeIngredient(
          ingredientName: 'Garlic',
          requiredQuantity: 2,
          unit: Unit.clove,
        ),
        RecipeIngredient(
          ingredientName: 'Soy Sauce',
          requiredQuantity: 20,
          unit: Unit.ml,
        ),
      ],
    ),
    
    Recipe(
      id: 'r4',
      name: 'Banana Smoothie',
      description: 'Creamy breakfast smoothie using ripe bananas.',
      imagePath: 'assets/images/banana_smoothie.png',
      ingredients: [
        RecipeIngredient(
          ingredientName: 'Banana',
          requiredQuantity: 2,
          unit: Unit.piece,
        ),
        RecipeIngredient(
          ingredientName: 'Milk',
          requiredQuantity: 250,
          unit: Unit.ml,
        ),
      ],
    ),
  ];

  for (final recipe in recipes) {
    recipeService.addRecipe(recipe);
  }

  
  final records = [
    CookingRecord(
      id: 'c1',
      recipeId: 'r1',
      recipeName: 'Egg Fried Rice',
      cookedAt: now.subtract(const Duration(days: 1, hours: 3)),
    ),
    CookingRecord(
      id: 'c2',
      recipeId: 'r2',
      recipeName: 'Garlic Egg Noodles',
      cookedAt: now.subtract(const Duration(days: 3, hours: 5)),
    ),
    CookingRecord(
      id: 'c3',
      recipeId: 'r1',
      recipeName: 'Egg Fried Rice',
      cookedAt: now.subtract(const Duration(days: 6)),
    ),
  ];

  for (final record in records) {
    cookingRecordService.addCookingRecord(record);
  }
}
