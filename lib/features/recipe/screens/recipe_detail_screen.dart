import 'package:flutter/material.dart';
import 'package:pantry_quest/model/recipe.dart';
import 'package:pantry_quest/model/recipeIngredient.dart';
import 'package:pantry_quest/service/cooking_service.dart';
import 'package:pantry_quest/service/pantry_service.dart';
import 'package:pantry_quest/service/recipe_service.dart';
import 'package:pantry_quest/shared/widgets/app_button.dart';
import 'package:pantry_quest/shared/widgets/async_state_view.dart';
import 'package:pantry_quest/shared/widgets/info_card.dart';

class RecipeDetailScreen extends StatefulWidget {
  final String recipeId;
  final RecipeService recipeService;
  final PantryService pantryService;
  final CookingService? cookingService;
  final Widget Function(BuildContext context, Recipe recipe)? editBuilder;
  final VoidCallback? onCooked;

  const RecipeDetailScreen({
    super.key,
    required this.recipeId,
    required this.recipeService,
    required this.pantryService,
    this.cookingService,
    this.editBuilder,
    this.onCooked,
  });

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  bool _isLoading = true;
  bool _isCooking = false;
  String? _errorMessage;
  Recipe? _recipe;
  bool _isAvailable = false;
  List<RecipeIngredient> _missing = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final recipe = widget.recipeService.getRecipeById(widget.recipeId);
      setState(() {
        _recipe = recipe;
        _isAvailable = recipe != null &&
            widget.recipeService.isRecipeAvailable(recipe, widget.pantryService);
        _missing = recipe == null
            ? const []
            : widget.recipeService.getMissingIngredients(
                recipe,
                widget.pantryService,
              );
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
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
    if (mounted) _load();
  }

  void _onCook() {
    final recipe = _recipe;
    if (recipe == null || !_isAvailable || _isCooking) return;
    setState(() => _isCooking = true);
    try {
      widget.cookingService?.recordMeal(
        recipeId: recipe.id,
        recordId: 'cook_${DateTime.now().millisecondsSinceEpoch}',
      );
      widget.onCooked?.call();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Cooked ${recipe.name}!')),
        );
      }
      _load();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) setState(() => _isCooking = false);
    }
  }

  String _qty(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toString();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 20, 8),
              child: Row(
                children: [
                  TextButton.icon(
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(Icons.chevron_left, color: Colors.black),
                    label: const Text(
                      'Back',
                      style: TextStyle(color: Colors.black, fontSize: 15),
                    ),
                  ),
                  const Expanded(
                    child: Text(
                      'Recipe',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w500,
                        color: Colors.black,
                      ),
                    ),
                  ),
                  const SizedBox(width: 72),
                ],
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
                        child: _buildDetailCard(_recipe!),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailCard(Recipe recipe) {
    final statusColor =
        _isAvailable ? Colors.green.shade600 : Colors.red.shade600;

    return InfoCard(
      padding: const EdgeInsets.all(16),
      radius: 22,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: SizedBox(
              height: 150,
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
              Text(
                _isAvailable ? 'Available' : 'Unavailable',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: statusColor,
                ),
              ),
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
          const SizedBox(height: 14),
          _ingredientBlock(
            title: 'Ingredient',
            emptyText: 'No ingredients.',
            rows: recipe.ingredients
                .map(
                  (i) => (
                    i.ingredientName,
                    '${_qty(i.requiredQuantity)} ${i.unit}',
                    false,
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 12),
          _ingredientBlock(
            title: 'Available',
            emptyText: 'None in pantry.',
            rows: recipe.ingredients.map((i) {
              final avail = widget.pantryService
                  .getAvailableQuantity(i.ingredientName, i.unit);
              return (i.ingredientName, '${_qty(avail)} ${i.unit}', false);
            }).toList(),
          ),
          const SizedBox(height: 14),
          _ingredientBlock(
            title: 'Missing Ingredient',
            emptyText: 'No missing ingredients.',
            rows: _missing
                .map(
                  (i) => (
                    i.ingredientName,
                    '${_qty(i.requiredQuantity)} ${i.unit}',
                    true,
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              AppButton(
                label: 'Edit',
                variant: AppButtonVariant.outlined,
                compact: true,
                onPressed: _onEdit,
              ),
              const SizedBox(width: 10),
              AppButton(
                label: 'Cook',
                compact: true,
                isLoading: _isCooking,
                onPressed: _isAvailable ? _onCook : null,
              ),
            ],
          ),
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
        errorBuilder: (_, __, ___) => fallback(),
      );
    }
    return Image.asset(
      trimmed,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => fallback(),
    );
  }

  Widget _ingredientBlock({
    required String title,
    required String emptyText,
    required List<(String, String, bool)> rows,
  }) {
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
        if (rows.isEmpty)
          Text(
            emptyText,
            style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
          )
        else
          for (final (name, qtyText, isMissing) in rows)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      '$name :',
                      style: TextStyle(
                        fontSize: 13,
                        color: isMissing
                            ? Colors.red.shade700
                            : Colors.grey.shade700,
                        fontWeight:
                            isMissing ? FontWeight.w600 : FontWeight.normal,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    qtyText,
                    style: TextStyle(
                      fontSize: 13,
                      color: isMissing
                          ? Colors.red.shade700
                          : Colors.grey.shade700,
                      fontWeight:
                          isMissing ? FontWeight.w600 : FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),
      ],
    );
  }
}