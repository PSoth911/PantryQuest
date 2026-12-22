import 'package:flutter/material.dart';
import 'package:pantry_quest/shared/widgets/app_button.dart';

class Inventorysummarycard extends StatelessWidget {
  const new({super.key});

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
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "MY PANTRY",
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.black,
                        ),
                      ),
                      const Text(
                        "24 Items",
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.only(right: 4.0),
                    child: AppButton(label: "View All", onPressed: ()=>{},variant: AppButtonVariant.secondary,compact: true,),
                  ),

                  
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  
                  AppButton(label: "3 Expiring Soon", onPressed: ()=>{},),
                  AppButton(label: "3 Missing", onPressed: ()=>{},),
                  

                  
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}