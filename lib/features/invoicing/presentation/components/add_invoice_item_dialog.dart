import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../inventory/domain/entities/stock_item.dart';
import '../../domain/entities/invoice_item.dart';

Future<InvoiceItem?> showAddInvoiceItemDialog({
  required BuildContext context,
  required List<StockItem> availableStock,
}) async {
  if (availableStock.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('No stock items available in inventory. Please add stock first.'),
        backgroundColor: AppColors.error,
      ),
    );
    return null;
  }

  StockItem selectedItem = availableStock.first;
  final qtyController = TextEditingController(text: '1');
  final priceController = TextEditingController(
    text: selectedItem.sellingPrice > 0
        ? selectedItem.sellingPrice.toStringAsFixed(2)
        : selectedItem.costPrice.toStringAsFixed(2),
  );
  final taxController = TextEditingController(
    text: selectedItem.taxPercentage.toStringAsFixed(1),
  );
  String selectedWarranty = 'None';
  final dialogFormKey = GlobalKey<FormState>();

  return showDialog<InvoiceItem>(
    context: context,
    builder: (dialogContext) {
      return StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: const Text('Add Item to Invoice'),
            content: Form(
              key: dialogFormKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<StockItem>(
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Select Inventory Item',
                        prefixIcon: Icon(Icons.inventory_2_outlined),
                      ),
                      initialValue: selectedItem,
                      items: availableStock.map((item) {
                        return DropdownMenuItem<StockItem>(
                          value: item,
                          child: Text(
                            '${item.name} (${item.quantity} available)',
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setDialogState(() {
                            selectedItem = val;
                            priceController.text = val.sellingPrice > 0
                                ? val.sellingPrice.toStringAsFixed(2)
                                : val.costPrice.toStringAsFixed(2);
                            taxController.text = val.taxPercentage.toStringAsFixed(1);
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: qtyController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Quantity',
                              prefixIcon: Icon(Icons.numbers),
                            ),
                            validator: (v) {
                              final q = int.tryParse(v ?? '');
                              if (q == null || q <= 0) return 'Invalid qty';
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: priceController,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            decoration: const InputDecoration(
                              labelText: 'Unit Price (\$)',
                              prefixIcon: Icon(Icons.attach_money),
                            ),
                            validator: (v) {
                              final p = double.tryParse(v ?? '');
                              if (p == null || p < 0) return 'Invalid price';
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: taxController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Tax Percentage (%)',
                        prefixIcon: Icon(Icons.percent_outlined),
                      ),
                      validator: (v) {
                        final t = double.tryParse(v ?? '');
                        if (t == null || t < 0) return 'Invalid tax';
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      decoration: const InputDecoration(
                        labelText: 'Warranty Period',
                        prefixIcon: Icon(Icons.verified_outlined),
                      ),
                      initialValue: selectedWarranty,
                      items: const [
                        DropdownMenuItem(value: 'None', child: Text('No Warranty')),
                        DropdownMenuItem(value: '1 Month', child: Text('1 Month')),
                        DropdownMenuItem(value: '3 Months', child: Text('3 Months')),
                        DropdownMenuItem(value: '6 Months', child: Text('6 Months')),
                        DropdownMenuItem(value: '1 Year', child: Text('1 Year')),
                        DropdownMenuItem(value: '2 Years', child: Text('2 Years')),
                      ],
                      onChanged: (val) {
                        if (val != null) {
                          setDialogState(() {
                            selectedWarranty = val;
                          });
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () {
                  if (dialogFormKey.currentState?.validate() ?? false) {
                    final item = InvoiceItem(
                      itemId: selectedItem.id,
                      itemName: selectedItem.name,
                      quantity: int.parse(qtyController.text),
                      unitPrice: double.parse(priceController.text),
                      taxPercentage: double.parse(taxController.text),
                      warrantyPeriod: selectedWarranty,
                    );
                    Navigator.pop(dialogContext, item);
                  }
                },
                child: const Text('Add to Invoice'),
              ),
            ],
          );
        },
      );
    },
  );
}