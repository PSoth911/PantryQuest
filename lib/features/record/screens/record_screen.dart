import 'package:flutter/material.dart';
import 'package:pantry_quest/features/record/widgets/cooking_record_widgets.dart';
import 'package:pantry_quest/model/cookingRecord.dart';
import 'package:pantry_quest/service/cooking_record_service.dart';
import 'package:pantry_quest/service/cooking_service.dart';
import 'package:pantry_quest/service/pantry_service.dart';
import 'package:pantry_quest/service/recipe_service.dart';
import 'package:pantry_quest/shared/widgets/app_header_bar.dart';
import 'package:pantry_quest/shared/widgets/async_state_view.dart';

typedef AvailabilityChecker = bool Function(CookingRecord record);
typedef CookAgainAction = Future<void> Function(CookingRecord record);

class RecordScreen extends StatefulWidget {
  final CookingRecordService? recordService;
  final CookingService? cookingService;
  final RecipeService? recipeService;
  final PantryService? pantryService;
  final AvailabilityChecker? onCheckAvailability;
  final CookAgainAction? onCookAgain;
  final String? Function(String recipeId)? imageUrlForRecipe;
  final VoidCallback? onRetry;
  final bool isLoading;
  final String? errorMessage;

  const RecordScreen({
    super.key,
    this.recordService,
    this.cookingService,
    this.recipeService,
    this.pantryService,
    this.onCheckAvailability,
    this.onCookAgain,
    this.imageUrlForRecipe,
    this.onRetry,
    this.isLoading = false,
    this.errorMessage,
  });

  @override
  State<RecordScreen> createState() => _RecordScreenState();
}

class _RecordScreenState extends State<RecordScreen> {
  final Set<String> _cookingRecordIds = {};

  List<CookingRecord> _loadRecords() {
    final service = widget.recordService;
    if (service == null) return const [];
    final records = List<CookingRecord>.from(service.getAllCookingRecords());
    records.sort((a, b) => b.cookedAt.compareTo(a.cookedAt));
    return records;
  }

  bool _isRecordAvailable(CookingRecord record) {
    final checker = widget.onCheckAvailability;
    if (checker != null) return checker(record);

    final recipeService = widget.recipeService;
    final pantryService = widget.pantryService;
    if (recipeService == null || pantryService == null) return true;

    final recipe = recipeService.getRecipeById(record.recipeId);
    if (recipe == null) return false;
    return recipeService.isRecipeAvailable(recipe, pantryService);
  }

  String? _imageUrlFor(CookingRecord record) {
    final resolver = widget.imageUrlForRecipe;
    if (resolver != null) return resolver(record.recipeId);
    return widget.recipeService?.getRecipeById(record.recipeId)?.imagePath;
  }

  Future<void> _handleCookAgain(CookingRecord record) async {
    if (_cookingRecordIds.contains(record.id)) return;

    // Recheck availability before triggering the existing cooking action.
    if (!_isRecordAvailable(record)) {
      _showFeedback(
        'Cannot cook "${record.recipeName}" right now: ingredients or recipe unavailable.',
        isError: true,
      );
      setState(() {});
      return;
    }

    setState(() {
      _cookingRecordIds.add(record.id);
    });

    try {
      final cookAgain = widget.onCookAgain;
      if (cookAgain != null) {
        await cookAgain(record);
      } else if (widget.cookingService != null) {
        final newId =
            '${record.recipeId}-${DateTime.now().microsecondsSinceEpoch}';
        widget.cookingService!.recordMeal(
          recipeId: record.recipeId,
          recordId: newId,
        );
      } else {
        throw StateError('Cooking action is not configured.');
      }

      if (!mounted) return;
      _showFeedback('Cooked "${record.recipeName}" again!');
    } catch (error) {
      if (!mounted) return;
      _showFeedback(_extractErrorMessage(error), isError: true);
    } finally {
      if (mounted) {
        setState(() {
          _cookingRecordIds.remove(record.id);
        });
      }
    }
  }

  String _extractErrorMessage(Object error) {
    if (error is ArgumentError) {
      return error.message?.toString() ?? 'Invalid request.';
    }
    if (error is StateError) return error.message;
    return error.toString();
  }

  void _showFeedback(String message, {bool isError = false}) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? Theme.of(context).colorScheme.error : null,
        ),
      );
  }

  void _handleRetry() {
    widget.onRetry?.call();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppHeaderBar(
                title: 'Cooking History',
                trailing: IconButton(
                  key: const Key('record_refresh_button'),
                  icon: const Icon(Icons.refresh),
                  tooltip: 'Refresh',
                  onPressed: _handleRetry,
                ),
              ),
              const SizedBox(height: 16),
              Expanded(child: _buildBody(context)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    final records = _loadRecords();
    final errorText = widget.errorMessage?.trim();
    final hasError = errorText != null && errorText.isNotEmpty;

    return AsyncStateView(
      isLoading: widget.isLoading,
      errorMessage: hasError ? errorText : null,
      isEmpty: !widget.isLoading && !hasError && records.isEmpty,
      emptyIcon: Icons.history,
      emptyTitle: 'No cooked meals yet',
      emptyMessage: 'Meals you cook will appear here so you can repeat them.',
      onRetry: _handleRetry,
      child: ListView.separated(
        key: const Key('cooking_record_list'),
        padding: const EdgeInsets.only(bottom: 16),
        itemCount: records.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final record = records[index];
          final isAvailable = _isRecordAvailable(record);
          return CookingRecordCard(
            record: record,
            imageUrl: _imageUrlFor(record),
            isAvailable: isAvailable,
            isCooking: _cookingRecordIds.contains(record.id),
            onCookAgain: () => _handleCookAgain(record),
          );
        },
      ),
    );
  }
}