import 'package:flutter/material.dart';
import 'package:pantry_quest/shared/widgets/empty_state.dart';
import 'package:pantry_quest/shared/widgets/app_header_bar.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.only(
          left: 20,
          right: 20,
          top: 25,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppHeaderBar(
              title: 'Good Morning!',
              subtitle: 'Ready to organize your pantry?',
              trailing: const CircleAvatar(child: Icon(Icons.person_outline)),
            ),

            const SizedBox(height: 30),

            Expanded(
              child: EmptyState(
                icon: Icons.home_work_outlined,
                title: 'Welcome to PantryQuest',
                message: 'This is Home Screen!',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
