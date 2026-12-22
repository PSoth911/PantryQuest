import 'package:flutter/material.dart';

class IngredientTile extends StatelessWidget {
  final String ingredientName;
  final double quantity;
  final String unit;
  final bool isMissing;

  const IngredientTile({
    super.key,
    required this.ingredientName,
    required this.quantity,
    required this.unit,
    this.isMissing = false,
  });

  static String formatQuantity(double value) {
    if (!value.isFinite) return value.toString();
    return value == value.roundToDouble()
        ? value.toInt().toString()
        : value.toString();
  }

  @override
  Widget build(BuildContext context) {
    final textColor = isMissing ? Colors.red.shade700 : Colors.grey.shade700;
    final fontWeight = isMissing ? FontWeight.w600 : FontWeight.normal;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              '$ingredientName :',
              style: TextStyle(
                fontSize: 13,
                color: textColor,
                fontWeight: fontWeight,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '${formatQuantity(quantity)} $unit',
            style: TextStyle(
              fontSize: 13,
              color: textColor,
              fontWeight: fontWeight,
            ),
          ),
        ],
      ),
    );
  }
}