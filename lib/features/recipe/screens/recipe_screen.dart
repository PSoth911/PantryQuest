import 'package:flutter/material.dart';
import 'package:pantry_quest/shared/widgets/app_page_header.dart';
import 'package:pantry_quest/shared/widgets/empty_state.dart';

class RecipeScreen extends StatelessWidget {
  const RecipeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.only(left: 20, right: 20, top: 25),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppPageHeader(title: "Recipe"),

            const SizedBox(height: 30),

            Expanded(
              child: EmptyState(
                icon: Icons.soup_kitchen_outlined,
                title: 'Welcome to PantryQuest',
                message: 'This is Recipe Screen!',
              ),
            ),
          ],
        ),
      ),
    );
  }
}