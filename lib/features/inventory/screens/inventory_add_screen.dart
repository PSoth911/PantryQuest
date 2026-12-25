import 'package:flutter/material.dart';
import 'package:pantry_quest/shared/widgets/app_button.dart';
import 'package:pantry_quest/shared/widgets/app_page_header.dart';
import 'package:pantry_quest/shared/widgets/app_text_field.dart';

class InventoryAddScreen extends StatefulWidget {
  const InventoryAddScreen({super.key});

  @override
  State<InventoryAddScreen> createState() => _InventoryAddScreenState();
}

class _InventoryAddScreenState extends State<InventoryAddScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController();
  final TextEditingController _unitController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        _dateController.text = '${picked.day}/${picked.month}/${picked.year}';
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _quantityController.dispose();
    _unitController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(left: 20, right: 20, top: 25),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppPageHeader(title: "Add Inventory"),

              const SizedBox(height: 30),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.black, width: 1),
                  ),

                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      GestureDetector(
                        onTap: () {
                          // You can add image selection functionality later.
                        },
                        child: Container(
                          height: 120,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade200,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                                child: Icon(
                                  Icons.add,
                                  size: 20,
                                  color: Colors.grey.shade700,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Add Image',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 15),
                      AppTextField(
                        hint: 'Ingredient name',
                        controller: _nameController,
                      ),

                      const SizedBox(height: 15),

                      Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: AppTextField(
                              hint: 'Quantity',
                              controller: _quantityController,
                              keyboardType: TextInputType.number,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            flex: 1,
                            child: AppTextField(
                              hint: 'Unit',
                              controller: _unitController,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 15),

                      AppTextField(
                        hint: 'Expired Date',
                        controller: _dateController,
                        readOnly: true,
                        onTap: _selectDate,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 30),

              AppButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                variant: AppButtonVariant.secondary,
                label: 'Cancel',
              ),
              const SizedBox(height: 10),
              AppButton(
                onPressed: () {
                  Navigator.pop(context);
                },

                label: 'Done',
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
