import 'package:flutter/material.dart';
import 'package:pantry_quest/features/home/widgets/inventory_summary_card.dart';
import 'package:pantry_quest/features/home/widgets/quick_access_card.dart';
import 'package:pantry_quest/features/home/widgets/ready_to_cook_card.dart';
import 'package:pantry_quest/shared/widgets/app_header_bar.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.only(left: 20, right: 20, top: 25),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppHeaderBar(
                title: 'PantryQuest',
                trailing: const CircleAvatar(child: Icon(Icons.person_outline)),
              ),

              const SizedBox(height: 30),
              AppHeaderBar(
                title: 'Good Morning!',
                subtitle: 'Ready to organize your pantry?',
              ),

              const SizedBox(height: 30),

              Text("Summaries",style: TextStyle(fontWeight: FontWeight.bold,fontSize: 16),),
              const SizedBox(height: 10),
              Inventorysummarycard(),
              const SizedBox(height: 30),

              Text("Quick Access",style: TextStyle(fontWeight: FontWeight.bold,fontSize: 16),),
              const SizedBox(height: 10),
              QuickAccessCard(),
              const SizedBox(height: 30),

              Text("Ready to Cook",style: TextStyle(fontWeight: FontWeight.bold,fontSize: 16),),
              const SizedBox(height: 10),
              ReadyToCookCard(),
              const SizedBox(height: 30),

              
             
            ],
          ),
        ),
      ),
    );
  }
}
