import 'package:flutter/material.dart';
import 'package:pantry_quest/shared/widgets/app_button.dart';

class RecipeActionBar extends StatelessWidget {
  final VoidCallback? onEdit;
  final VoidCallback? onCook;
  final bool isAvailable;
  final bool isCooking;

  const RecipeActionBar({
    super.key,
    required this.onEdit,
    required this.onCook,
    required this.isAvailable,
    this.isCooking = false,
  });

  @override
  Widget build(BuildContext context) {
    final canCook = isAvailable && onCook != null && !isCooking;

    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        AppButton(
          key: const Key('recipe_edit_button'),
          label: 'Edit',
          variant: AppButtonVariant.outlined,
          compact: true,
          onPressed: onEdit,
        ),
        const SizedBox(width: 10),
        AppButton(
          key: const Key('recipe_cook_button'),
          label: 'Cook',
          compact: true,
          isLoading: isCooking,
          onPressed: canCook ? onCook : null,
        ),
      ],
    );
  }
}