import 'package:flutter/material.dart';
import 'package:pantry_quest/features/recipe/widgets/availability_status.dart';
import 'package:pantry_quest/model/recipe.dart';
import 'package:pantry_quest/shared/widgets/info_card.dart';

class RecipeDetailCard extends StatelessWidget {
  final Recipe recipe;
  final bool isAvailable;
  final Widget? child;
  final double imageHeight;

  const RecipeDetailCard({
    super.key,
    required this.recipe,
    required this.isAvailable,
    this.child,
    this.imageHeight = 150,
  });

  @override
  Widget build(BuildContext context) {
    return InfoCard(
      padding: const EdgeInsets.all(16),
      radius: 22,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: SizedBox(
              height: imageHeight,
              width: double.infinity,
              child: _buildImage(recipe.imagePath),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Text(
                  recipe.name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                    color: Colors.black,
                  ),
                ),
              ),
              AvailabilityStatus(isAvailable: isAvailable),
            ],
          ),
          if (recipe.description != null &&
              recipe.description!.trim().isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              recipe.description!,
              style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
            ),
          ],
          if (child != null) ...[
            const SizedBox(height: 14),
            child!,
          ],
        ],
      ),
    );
  }

  Widget _buildImage(String path) {
    final trimmed = path.trim();
    Widget fallback() => Container(
          color: Colors.grey.shade300,
          alignment: Alignment.center,
          child: Icon(
            Icons.restaurant_menu_outlined,
            size: 40,
            color: Colors.grey.shade600,
          ),
        );
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return Image.network(
        trimmed,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => fallback(),
      );
    }
    return Image.asset(
      trimmed,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => fallback(),
    );
  }
}