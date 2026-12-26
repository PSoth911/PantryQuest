import 'package:pantry_quest/model/unit.dart';

class RecipeIngredient {
  String _ingredientName;
  double _requiredQuantity;
  Unit _unit;

  RecipeIngredient({
    required String ingredientName,
    required double requiredQuantity,
    required this._unit,
  }) : _ingredientName = _validateName(ingredientName),
       _requiredQuantity = _validateQuantity(requiredQuantity);

  String get ingredientName => _ingredientName;
  double get requiredQuantity => _requiredQuantity;
  Unit get unit => _unit;

  static String _validateName(String value) {
    final trimmedValue = value.trim();
    if (trimmedValue.isEmpty) {
      throw ArgumentError('Ingredient name cannot be empty.');
    }
    return trimmedValue;
  }

  static double _validateQuantity(double value) {
    if (value <= 0 || !value.isFinite) {
      throw ArgumentError('Required quantity must be greater than zero.');
    }
    return value;
  }


  set ingredientName(String value) {
    _ingredientName = _validateName(value);
  }

  set requiredQuantity(double value) {
    _requiredQuantity = _validateQuantity(value);
  }

  set unit(Unit value) {
    _unit = value;
  }

  RecipeIngredient copy() {
    return RecipeIngredient(
      ingredientName: ingredientName,
      requiredQuantity: requiredQuantity,
      unit: unit,
    );
  }
}
