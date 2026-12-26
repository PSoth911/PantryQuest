import 'package:flutter/material.dart';
import 'package:pantry_quest/model/pantryItem.dart';
import 'package:pantry_quest/shared/widgets/app_button.dart';

class InventoryCard extends StatelessWidget {
  final PantryItem pantryItem;
  final VoidCallback? onEdit;
  const InventoryCard({super.key,required this.pantryItem,required this.onEdit});

  String _formatDate(DateTime? date) {
    if (date == null) return 'No expiry';
    return '${date.day}/${date.month}/${date.year}';
  }

  String _formatQuantity(double qty) {
    return qty % 1 == 0 ? qty.toInt().toString() : qty.toString();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 100,
      child: Card(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: Colors.grey.shade400, width: 1),
        ),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.green.shade100,
                  borderRadius: BorderRadius.circular(20),
                ),
                width: 80,
                height: 80,
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      pantryItem.name,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      '${_formatQuantity(pantryItem.quantity)} : ${pantryItem.unit.name}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: 80,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _formatDate(pantryItem.expiryDate),
                      style: TextStyle(fontSize: 12, color: Colors.black),
                    ),
                    AppButton(label: "Edit", onPressed: onEdit,compact: true,),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
