import 'package:flutter/material.dart';
import 'package:pantry_quest/model/ingredient_category.dart';
import 'package:pantry_quest/model/pantryItem.dart';
import 'package:pantry_quest/model/unit.dart';
import 'package:pantry_quest/shared/widgets/app_button.dart';
import 'package:pantry_quest/shared/widgets/app_page_header.dart';
import 'package:pantry_quest/shared/widgets/app_text_field.dart';
import 'package:uuid/uuid.dart';

class InventoryAddScreen extends StatefulWidget {
  final PantryItem? initialItem;
  const InventoryAddScreen({super.key, this.initialItem});

  @override
  State<InventoryAddScreen> createState() => _InventoryAddScreenState();
}

class _InventoryAddScreenState extends State<InventoryAddScreen> {
  final Uuid _uuid = const Uuid();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();
  Unit? _selectedUnit;
  IngredientCategory? _selectedCategory;
  DateTime? _selectedExpiryDate;

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedExpiryDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        _selectedExpiryDate = picked;
        _dateController.text = '${picked.day}/${picked.month}/${picked.year}';
      });
    }
  }

  void _onDone() {
    final name = _nameController.text.trim();
    final quantity = double.tryParse(_quantityController.text.trim());

    if (name.isEmpty ||
        quantity == null ||
        quantity <= 0 ||
        !quantity.isFinite ||
        _selectedUnit == null ||
        _selectedCategory == null) {
      return;
    }

    final item = PantryItem(
      id: widget.initialItem?.id ?? _uuid.v4(),
      name: name,
      quantity: quantity,
      unit: _selectedUnit!,
      expiryDate: _selectedExpiryDate,
      category: _selectedCategory!,
    );

    Navigator.pop(context, item);
  }

  @override
  void initState() {
    super.initState();
    final item = widget.initialItem;
    if (item != null) {
      _nameController.text = item.name;
      _quantityController.text = item.quantity % 1 == 0
          ? item.quantity.toInt().toString()
          : item.quantity.toString();
      _selectedUnit = item.unit;
      _selectedCategory = item.category;
      _selectedExpiryDate = item.expiryDate;
      if (item.expiryDate != null) {
        final d = item.expiryDate!;
        _dateController.text = '${d.day}/${d.month}/${d.year}';
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _quantityController.dispose();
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
              AppPageHeader(
                title: widget.initialItem != null
                    ? 'Edit Inventory'
                    : 'Add Inventory',
              ),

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
                            child: DropdownButtonFormField<Unit>(
                              isExpanded: true,
                              isDense: true,
                              value: _selectedUnit,
                              decoration: InputDecoration(
                                hintText: 'Unit',
                                border: OutlineInputBorder(),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(30),
                                  borderSide: const BorderSide(
                                    color: Colors.grey,
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(30),
                                  borderSide: const BorderSide(
                                    color: Colors.black,
                                    width: 1,
                                  ),
                                ),
                              ),
                              items: Unit.values.map((unit) {
                                return DropdownMenuItem<Unit>(
                                  value: unit,
                                  child: Text(unit.name),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setState(() {
                                  _selectedUnit = value;
                                });
                              },
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 15),
                      DropdownButtonFormField<IngredientCategory>(
                        value: _selectedCategory,
                        isExpanded: true,
                        isDense: true,
                        decoration: InputDecoration(
                          hintText: 'Select Category',
                          border: OutlineInputBorder(),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(30),
                            borderSide: const BorderSide(color: Colors.grey),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(30),
                            borderSide: const BorderSide(
                              color: Colors.black,
                              width: 1,
                            ),
                          ),
                        ),
                        items: IngredientCategory.values.map((category) {
                          return DropdownMenuItem<IngredientCategory>(
                            value: category,
                            child: Text(category.name),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedCategory = value;
                          });
                        },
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
              AppButton(onPressed: _onDone, label: 'Done'),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
