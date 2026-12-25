import 'package:flutter/material.dart';
import 'package:pantry_quest/features/expired/widgets/expired_card.dart';
import 'package:pantry_quest/model/pantryItem.dart';
import 'package:pantry_quest/service/pantry_service.dart';
import 'package:pantry_quest/shared/widgets/app_button.dart';
import 'package:pantry_quest/shared/widgets/app_page_header.dart';
import 'package:pantry_quest/shared/widgets/empty_state.dart';

class ExpiredScreen extends StatefulWidget {
  final PantryService pantryService;
  const ExpiredScreen({super.key, required this.pantryService});

  @override
  State<ExpiredScreen> createState() => _ExpiredScreenState();
}

class _ExpiredScreenState extends State<ExpiredScreen> {
  String _selectedCategory = 'All';

  final List<String> _categories = [
    'All',
    'Ingredient nearly expired',
    'Expired',
  ];

  List<PantryItem> _getItemsByFilter() {
    final items = switch (_selectedCategory) {
      'All' => [
        ...widget.pantryService.getAllExpired(),
        ...widget.pantryService.getAllExpiredSoon(),
      ],
      'Expired' => widget.pantryService.getAllExpired().toList(),
      'Ingredient nearly expired' =>
        widget.pantryService.getAllExpiredSoon().toList(),
      _ => <PantryItem>[],
    };

    items.sort((a, b) => a.expiryDate!.compareTo(b.expiryDate!));

    return items;
  }

  @override
  Widget build(BuildContext context) {
    final items = _getItemsByFilter();
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.only(left: 20, right: 20, top: 25),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppPageHeader(title: "Expired"),

            const SizedBox(height: 30),

            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _categories.map((cat) {
                  return Padding(
                    padding: EdgeInsets.only(right: 8),
                    child: AppButton(
                      label: cat,
                      onPressed: () => setState(() {
                        _selectedCategory = cat;
                      }),
                      compact: true,
                      variant: cat == _selectedCategory
                          ? AppButtonVariant.primary
                          : AppButtonVariant.outlined,
                    ),
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 30),
            Expanded(
              child: items.isEmpty?
              const EmptyState(
                      icon: Icons.check_circle_outline,
                      title: 'All Good!',
                      message: 'No items in this category.',
                    ):ListView.separated(
                      itemCount: items.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        return ExpiredCard(pantryItem: items[index]);
                      },
                    ),
              )
          ],
        ),
      ),
    );
  }
}
