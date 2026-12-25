import 'package:flutter/material.dart';
import 'package:pantry_quest/features/expired/widgets/expired_card.dart';
import 'package:pantry_quest/shared/widgets/app_button.dart';
import 'package:pantry_quest/shared/widgets/app_page_header.dart';


class ExpiredScreen extends StatefulWidget {
  const ExpiredScreen({super.key});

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
  @override
  Widget build(BuildContext context) {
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
                      variant: cat==_selectedCategory? AppButtonVariant.primary
                          : AppButtonVariant.outlined,
                    ),
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 30),
            ExpiredCard(),
            const SizedBox(height: 10),
            ExpiredCard(),


          ],
        ),
      ),
    );
  }
}
