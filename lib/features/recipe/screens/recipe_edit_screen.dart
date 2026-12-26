import 'package:flutter/material.dart';
import 'package:pantry_quest/model/recipe.dart';
import 'package:pantry_quest/model/recipeIngredient.dart';
import 'package:pantry_quest/model/unit.dart';
import 'package:pantry_quest/service/recipe_service.dart';
import 'package:pantry_quest/shared/widgets/app_button.dart';
import 'package:pantry_quest/shared/widgets/info_card.dart';

class RecipeEditScreen extends StatefulWidget {
  final RecipeService recipeService;
  final Recipe? initialRecipe;

  const RecipeEditScreen({
    super.key,
    required this.recipeService,
    this.initialRecipe,
  });

  @override
  State<RecipeEditScreen> createState() => _RecipeEditScreenState();
}

class _RecipeEditScreenState extends State<RecipeEditScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _imageController;
  final List<_IngredientDraft> _ingredientDrafts = [];
  String? _errorMessage;

  bool get _isEditing => widget.initialRecipe != null;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialRecipe;
    _nameController = TextEditingController(text: initial?.name ?? '');
    _imageController = TextEditingController(
      text: initial?.imagePath ?? 'assets/images/placeholder_meal.png',
    );

    if (initial != null && initial.ingredients.isNotEmpty) {
      for (final item in initial.ingredients) {
        _ingredientDrafts.add(
          _IngredientDraft(
            name: item.ingredientName,
            quantity: _formatQty(item.requiredQuantity),
            selectedUnit: item.unit,
          ),
        );
      }
    } else {
      _ingredientDrafts.add(_IngredientDraft());
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _imageController.dispose();
    for (final draft in _ingredientDrafts) {
      draft.dispose();
    }
    super.dispose();
  }

  String _formatQty(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toString();

  void _addIngredientRow() {
    setState(() {
      _errorMessage = null;
      _ingredientDrafts.add(_IngredientDraft());
    });
  }

  void _removeIngredientRow(int index) {
    if (_ingredientDrafts.length <= 1) return;
    setState(() {
      _errorMessage = null;
      final removed = _ingredientDrafts.removeAt(index);
      removed.dispose();
    });
  }

  void _pickImagePreset() {
    final samples = [
      'assets/images/placeholder_meal.png',
      'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=800',
    ];
    final current = _imageController.text.trim();
    final nextIndex = (samples.indexOf(current) + 1) % samples.length;
    setState(() {
      _imageController.text = samples[nextIndex];
    });
  }

  void _onDone() {
    setState(() => _errorMessage = null);

    final name = _nameController.text.trim();
    final imagePath = _imageController.text.trim();

    if (name.isEmpty) {
      setState(() => _errorMessage = 'Please enter a recipe name.');
      return;
    }
    if (imagePath.isEmpty) {
      setState(() => _errorMessage = 'Please provide an image path.');
      return;
    }

    final parsedIngredients = <RecipeIngredient>[];
    for (var i = 0; i < _ingredientDrafts.length; i++) {
      final draft = _ingredientDrafts[i];
      final ingName = draft.nameController.text.trim();
      final qtyText = draft.quantityController.text.trim();
      final unit = draft.selectedUnit;
      final qty = double.tryParse(qtyText);

      if (ingName.isEmpty ||
          unit == null ||
          qty == null ||
          qty <= 0 ||
          !qty.isFinite) {
        setState(() {
          _errorMessage =
              'Row ${i + 1}: enter ingredient name, positive quantity, and unit.';
        });
        return;
      }

      parsedIngredients.add(
        RecipeIngredient(
          ingredientName: ingName,
          requiredQuantity: qty,
          unit: unit,
        ),
      );
    }

    try {
      if (_isEditing) {
        final updated = Recipe(
          id: widget.initialRecipe!.id,
          name: name,
          description: widget.initialRecipe!.description,
          imagePath: imagePath,
          ingredients: parsedIngredients,
        );
        widget.recipeService.updateRecipe(updated);
      } else {
        final recipe = Recipe(
          id: 'recipe_${DateTime.now().microsecondsSinceEpoch}',
          name: name,
          imagePath: imagePath,
          ingredients: parsedIngredients,
        );
        widget.recipeService.addRecipe(recipe);
      }

      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      setState(() => _errorMessage = e.toString());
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
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                child: InfoCard(
                  padding: const EdgeInsets.all(16),
                  radius: 22,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GestureDetector(
                        onTap: _pickImagePreset,
                        child: Container(
                          height: 130,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade200,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                                child: Icon(
                                  Icons.add,
                                  size: 16,
                                  color: Colors.grey.shade700,
                                ),
                              ),
                              if (_imageController.text.trim().isNotEmpty) ...[
                                const SizedBox(height: 6),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                  ),
                                  child: Text(
                                    _imageController.text.trim(),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.grey.shade700,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: _nameController,
                        decoration: InputDecoration(
                          hintText: 'Recipe name',
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                            borderSide: BorderSide(color: Colors.grey.shade400),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                            borderSide: BorderSide(color: Colors.grey.shade400),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Ingredient',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 10),
                      for (var i = 0; i < _ingredientDrafts.length; i++) ...[
                        _IngredientDraftRow(
                          draft: _ingredientDrafts[i],
                          canRemove: _ingredientDrafts.length > 1,
                          onRemove: () => _removeIngredientRow(i),
                        ),
                        const SizedBox(height: 10),
                      ],
                      AppButton(
                        label: 'Add',
                        expand: true,
                        onPressed: _addIngredientRow,
                      ),
                      if (_errorMessage != null) ...[
                        const SizedBox(height: 12),
                        Text(
                          _errorMessage!,
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.red.shade700,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      Align(
                        alignment: Alignment.centerRight,
                        child: AppButton(
                          label: 'Done',
                          compact: true,
                          onPressed: _onDone,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _IngredientDraft {
  final TextEditingController nameController;
  final TextEditingController quantityController;
  Unit? selectedUnit;

  _IngredientDraft({String name = '', String quantity = '', this.selectedUnit})
    : nameController = TextEditingController(text: name),
      quantityController = TextEditingController(text: quantity);

  void dispose() {
    nameController.dispose();
    quantityController.dispose();
  }
}

class _IngredientDraftRow extends StatelessWidget {
  final _IngredientDraft draft;
  final bool canRemove;
  final VoidCallback onRemove;

  const _IngredientDraftRow({
    required this.draft,
    required this.canRemove,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 4,
            child: TextField(
              controller: draft.nameController,
              style: const TextStyle(fontSize: 12),
              decoration: const InputDecoration(
                hintText: 'Ingredient name',
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 6,
                  vertical: 6,
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            flex: 2,
            child: TextField(
              controller: draft.quantityController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              style: const TextStyle(fontSize: 12),
              decoration: InputDecoration(
                hintText: 'Quantity',
                filled: true,
                fillColor: Colors.white,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 6,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            flex: 2,
            child: DropdownButtonFormField<Unit>(
              value: draft.selectedUnit,
              isExpanded: true,
              isDense: true,
              decoration: InputDecoration(
                hintText: 'Unit',
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 6,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
              items: Unit.values.map((unit) {
                return DropdownMenuItem<Unit>(
                  value: unit,
                  child: Text(unit.name, style: const TextStyle(fontSize: 12)),
                );
              }).toList(),
              onChanged: (value) {
                draft.selectedUnit = value;
              },
            ),
          ),
          if (canRemove) ...[
            const SizedBox(width: 4),
            InkWell(
              onTap: onRemove,
              child: Icon(Icons.close, size: 16, color: Colors.grey.shade700),
            ),
          ],
        ],
      ),
    );
  }
}
