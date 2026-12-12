import 'package:flutter/material.dart';
import 'package:pantry_quest/shared/widgets/app_page_header.dart';
import 'package:pantry_quest/shared/widgets/empty_state.dart';

class ExpiredScreen extends StatelessWidget {
  const ExpiredScreen({super.key});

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

            Expanded(
              child: EmptyState(
                icon: Icons.calendar_month_outlined,
                title: 'Welcome to PantryQuest',
                message: 'This is Expired Screen!',
              ),
            ),
          ],
        ),
      ),
    );
  }
}