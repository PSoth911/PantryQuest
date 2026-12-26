import 'package:flutter/material.dart';
import 'package:pantry_quest/shared/widgets/app_button.dart';

class Inventorysummarycard extends StatelessWidget {
  final int totalItems;
  final int expiringSoonCount;
  final int expiredCount;
  final VoidCallback? onViewAll;
  final VoidCallback? onExpiringSoon;
  final VoidCallback? onExpired;
  const Inventorysummarycard({super.key, required this.totalItems, required this.expiringSoonCount, required this.expiredCount,required this.onViewAll,required this.onExpiringSoon,required this.onExpired});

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
                      Text(
                        "$totalItems Items",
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
                    child: AppButton(label: "View All", onPressed: onViewAll,variant: AppButtonVariant.secondary,compact: true,),
                  ),

                  
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  
                  AppButton(label: "$expiringSoonCount Expiring Soon", onPressed: onExpiringSoon,),
                  AppButton(label: "$expiredCount Expired", onPressed: onExpired,),
                  

                  
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}