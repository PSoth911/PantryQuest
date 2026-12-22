import 'package:flutter/material.dart';

class ReadyToCookCard extends StatelessWidget {
  const ReadyToCookCard({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity, 
      height: 150,           
      child: Card(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadiusGeometry.circular(20),
          side: BorderSide(
            color: Colors.grey.shade400,
            width: 1
          )
        ),
        child: Column(
          children: [
            Text("ReadyToCookCard"),
          ],
        ),
      ),
    );
  }
}