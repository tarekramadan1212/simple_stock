import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/stock_item.dart';
import '../bloc/inventory_cubit.dart';


void showAddOrEditItemDialog({StockItem? item, required BuildContext context})
{

  showDialog(
    context: context,
    builder: (dialogContext) {
      return ShowAddOrEditItemDialog(item: item);
    },
  );
}



class ShowAddOrEditItemDialog extends StatefulWidget {
  final StockItem? item;
  const ShowAddOrEditItemDialog({super.key,this.item});

  @override
  State<ShowAddOrEditItemDialog> createState() => _ShowAddOrEditItemDialogState();
}

class _ShowAddOrEditItemDialogState extends State<ShowAddOrEditItemDialog> {
  final nameController = TextEditingController();
  final categoryController = TextEditingController();
  final brandController = TextEditingController();
  final costPriceController = TextEditingController();
  final sellingPriceController = TextEditingController();
  final quantityController = TextEditingController();
  final taxPercentageController = TextEditingController();
  final formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    nameController.text = widget.item?.name ?? '';
    categoryController.text = widget.item?.category ?? 'None';
    brandController.text = widget.item?.brand ?? 'None';
    costPriceController.text = widget.item != null ? widget.item!.costPrice.toStringAsFixed(2) : '';
    sellingPriceController.text = widget.item != null ? widget.item!.sellingPrice.toStringAsFixed(2) : '';
    quantityController.text = widget.item != null ? widget.item!.quantity.toString() : '0';
    taxPercentageController.text = widget.item != null ? widget.item!.taxPercentage.toStringAsFixed(1) : '10.0';
  }

  @override
  void dispose() {
    nameController.dispose();
    categoryController.dispose();
    brandController.dispose();
    costPriceController.dispose();
    sellingPriceController.dispose();
    quantityController.dispose();
    taxPercentageController.dispose();
    super.dispose();

  }
  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      title: Text(widget.item == null ? 'Add New Stock Item' : 'Edit Stock Item'),
      content: Form(
        key: formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                textInputAction: TextInputAction.next,
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Item Name',
                  prefixIcon: Icon(Icons.inventory_2_outlined),
                ),
                validator: (v) => v == null || v.trim().isEmpty ? 'Enter item name' : null,
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: brandController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Company - Brand',
                  prefixIcon: Icon(Icons.branding_watermark_outlined),
                ),
                validator: (v) => v == null || v.trim().isEmpty ? 'Enter item Brand' : null,
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: categoryController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Category',
                  prefixIcon: Icon(Icons.category_outlined),
                ),
                validator: (v) => v == null || v.trim().isEmpty ? 'Enter item category' : null,
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: costPriceController,
                textInputAction: TextInputAction.next,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Cost Price (\$)',
                  prefixIcon: Icon(Icons.attach_money),
                ),
                validator: (v) {
                  if (v == null || double.tryParse(v) == null) {
                    return 'Enter valid cost price';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: sellingPriceController,
                textInputAction: TextInputAction.next,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Selling Price (\$)',
                  prefixIcon: Icon(Icons.sell_outlined),
                ),
                validator: (v) {
                  if (v == null || double.tryParse(v) == null) {
                    return 'Enter valid selling price';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: taxPercentageController,
                textInputAction: TextInputAction.next,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Tax Percentage (%)',
                  prefixIcon: Icon(Icons.percent_outlined),
                ),
                validator: (v) {
                  if (v == null || double.tryParse(v) == null || double.parse(v) < 0) {
                    return 'Enter valid tax percentage';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: quantityController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Quantity',
                  prefixIcon: Icon(Icons.format_list_numbered),
                ),
                validator: (v) {
                  if (v == null || int.tryParse(v) == null) {
                    return 'Enter valid quantity';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            if (formKey.currentState?.validate() ?? false) {
              final newItem = StockItem(
                id: widget.item?.id ?? '',
                name: nameController.text.trim(),
                category: categoryController.text.trim(),
                brand: brandController.text.trim(),
                costPrice: double.parse(costPriceController.text),
                sellingPrice: double.parse(sellingPriceController.text),
                quantity: int.parse(quantityController.text),
                taxPercentage: double.parse(taxPercentageController.text),
                updatedAt: DateTime.now(),
              );
              Navigator.pop(context);
              context.read<InventoryCubit>().saveStockItem(newItem);
            }
          },
          child: const Text('Save Item'),
        ),
      ],
    );
  }
}
