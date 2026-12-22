import 'package:flutter/material.dart';
import 'package:pantry_quest/features/recipe/screens/recipe_detail_screen.dart';
import 'package:pantry_quest/model/recipe.dart';
import 'package:pantry_quest/service/cooking_service.dart';
import 'package:pantry_quest/service/pantry_service.dart';
import 'package:pantry_quest/service/recipe_service.dart';
import 'package:pantry_quest/shared/widgets/app_button.dart';
import 'package:pantry_quest/shared/widgets/app_page_header.dart';
import 'package:pantry_quest/shared/widgets/async_state_view.dart';
import 'package:pantry_quest/shared/widgets/info_card.dart';

class RecipeScreen extends StatefulWidget {
  final RecipeService? recipeService;
  final PantryService? pantryService;
  final CookingService? cookingService;
  final Widget Function(BuildContext context)? addBuilder;
  final Widget Function(BuildContext context, Recipe recipe)? editBuilder;
  final VoidCallback? onCooked;
  final ValueChanged<int>? onNavTap;

  const RecipeScreen({
    super.key,
    this.recipeService,
    this.pantryService,
    this.cookingService,
    this.addBuilder,
    this.editBuilder,
    this.onCooked,
    this.onNavTap,
  });

  @override
  State<RecipeScreen> createState() => _RecipeScreenState();
}

class _RecipeScreenState extends State<RecipeScreen> {
  final RecipeService _defaultRecipeService = RecipeService();
  final PantryService _defaultPantryService = PantryService();

  RecipeService get _recipeService =>
      widget.recipeService ?? _defaultRecipeService;
  PantryService get _pantryService =>
      widget.pantryService ?? _defaultPantryService;

  bool _isLoading = true;
  bool _onlyAvailable = false;
  String? _errorMessage;
  List<Recipe> _recipes = const [];

  @override
  void initState() {
    super.initState();
    _loadRecipes();
  }

  void _loadRecipes() {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final items = _recipeService.getAllRecipes();
      setState(() {
        _recipes = items;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _openDetail(Recipe recipe) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => RecipeDetailScreen(
          recipeId: recipe.id,
          recipeService: _recipeService,
          pantryService: _pantryService,
          cookingService: widget.cookingService,
          editBuilder: widget.editBuilder,
          onCooked: () {
            widget.onCooked?.call();
            if (mounted) _loadRecipes();
          },
          onNavTap: widget.onNavTap == null
              ? null
              : (index) {
                  Navigator.of(context).maybePop();
                  widget.onNavTap!(index);
                },
        ),
      ),
    );
    if (mounted) _loadRecipes();
  }

  Future<void> _openAdd() async {
    if (widget.addBuilder == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add recipe screen coming in next step.')),
      );
      return;
    }
    await Navigator.of(context)
        .push(MaterialPageRoute(builder: (ctx) => widget.addBuilder!(ctx)));
    if (mounted) _loadRecipes();
  }

  @override
  Widget build(BuildContext context) {
    final visibleRecipes = _onlyAvailable
        ? _recipes
              .where((r) => _recipeService.isRecipeAvailable(r, _pantryService))
              .toList()
        : _recipes;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Center(child: AppPageHeader(title: 'Recipe')),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      AppButton(
                        label: 'All Recipe',
                        compact: true,
                        variant: !_onlyAvailable
                            ? AppButtonVariant.primary
                            : AppButtonVariant.outlined,
                        onPressed: () => setState(() => _onlyAvailable = false),
                      ),
                      const SizedBox(width: 8),
                      AppButton(
                        label: 'Available',
                        compact: true,
                        variant: _onlyAvailable
                            ? AppButtonVariant.primary
                            : AppButtonVariant.outlined,
                        onPressed: () => setState(() => _onlyAvailable = true),
                      ),
                    ],
                  ),
                  SizedBox(
                    width: 36,
                    height: 36,
                    child: OutlinedButton(
                      onPressed: _openAdd,
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.zero,
                        foregroundColor: Colors.black,
                        side: BorderSide(color: Colors.grey.shade500),
                        shape: const CircleBorder(),
                      ),
                      child: const Icon(Icons.add, size: 18),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Expanded(
                child: AsyncStateView(
                  isLoading: _isLoading,
                  errorMessage: _errorMessage,
                  isEmpty:
                      !_isLoading &&
                      _errorMessage == null &&
                      visibleRecipes.isEmpty,
                  emptyIcon: Icons.soup_kitchen_outlined,
                  emptyTitle: 'No Recipes Yet',
                  emptyMessage: _onlyAvailable
                      ? 'No recipes currently have all ingredients available.'
                      : 'Tap + to add your first recipe.',
                  onRetry: _loadRecipes,
                  child: ListView.separated(
                    padding: const EdgeInsets.only(bottom: 16),
                    itemCount: visibleRecipes.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (_, index) {
                      final recipe = visibleRecipes[index];
                      final isAvailable = _recipeService.isRecipeAvailable(
                        recipe,
                        _pantryService,
                      );
                      return _RecipeListCard(
                        recipe: recipe,
                        isAvailable: isAvailable,
                        onGo: () => _openDetail(recipe),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecipeListCard extends StatelessWidget {
  final Recipe recipe;
  final bool isAvailable;
  final VoidCallback onGo;

  const _RecipeListCard({
    required this.recipe,
    required this.isAvailable,
    required this.onGo,
  });

  @override
  Widget build(BuildContext context) {
    final statusColor = isAvailable
        ? Colors.green.shade600
        : Colors.red.shade600;
    final path = recipe.imagePath.trim();
    final isNetwork = path.startsWith('http://') || path.startsWith('https://');

    Widget fallback() => Container(
      color: Colors.grey.shade300,
      child: const Icon(Icons.restaurant_menu_outlined, color: Colors.black54),
    );

    return InfoCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      radius: 18,
      child: InkWell(
        onTap: onGo,
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                width: 68,
                height: 68,
                child: isNetwork
                    ? Image.network(
                        path,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => fallback(),
                      )
                    : Image.asset(
                        path,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => fallback(),
                      ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    recipe.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    isAvailable ? 'Available' : 'Unavailable',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: statusColor,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            AppButton(label: 'Go', compact: true, onPressed: onGo),
          ],
        ),
      ),
    );
  }
}
