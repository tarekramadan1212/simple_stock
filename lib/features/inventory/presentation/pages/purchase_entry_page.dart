import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:simple_stock/shared/state_management/bloc_status.dart';

import '../../../../core/constants/app_colors.dart';
import '../../domain/entities/purchase_order.dart';
import '../bloc/inventory_cubit.dart';
import '../bloc/inventory_state.dart';

class PurchaseEntryPage extends StatefulWidget {
  final String? preselectedItemId;
  final String? preselectedItemName;
  final double? unitCostPrice;

  const PurchaseEntryPage({
    super.key,
    this.preselectedItemId,
    this.preselectedItemName,
    this.unitCostPrice,
  });

  @override
  State<PurchaseEntryPage> createState() => _PurchaseEntryPageState();
}

class _PurchaseEntryPageState extends State<PurchaseEntryPage> {
  final _formKey = GlobalKey<FormState>();

  final _supplierNameController = TextEditingController();
  final _supplierPhoneController = TextEditingController();
  final _itemNameController = TextEditingController();
  final _categoryController = TextEditingController();
  final _brandController = TextEditingController();
  final _quantityController = TextEditingController(text: '1');
  final _unitCostController = TextEditingController();
  final _sellingPriceController = TextEditingController();
  final _taxPercentageController = TextEditingController(text: '10');

  String? _selectedItemId;
  String? _selectedPartyId;

  double _totalAmount = 0.0;

  @override
  void initState() {
    super.initState();
    if (widget.preselectedItemId != null) {
      _selectedItemId = widget.preselectedItemId;
    }
    if (widget.preselectedItemName != null) {
      _itemNameController.text = widget.preselectedItemName!;
    }
    if (widget.unitCostPrice != null) {
      _unitCostController.text = widget.unitCostPrice!.toStringAsFixed(2);
    }

    _recalculateTotal();
    _fetchExistingData();
  }

  @override
  void dispose() {
    _supplierNameController.dispose();
    _supplierPhoneController.dispose();
    _itemNameController.dispose();
    _categoryController.dispose();
    _brandController.dispose();
    _quantityController.dispose();
    _unitCostController.dispose();
    _sellingPriceController.dispose();
    _taxPercentageController.dispose();
    super.dispose();
  }

  void _fetchExistingData() async {
    final cubit = context.read<InventoryCubit>();
    Future.wait([cubit.fetchParties(type: 'SUPPLIER'), cubit.fetchStockItems()]);
  }

  void _recalculateTotal() {
    final qty = int.tryParse(_quantityController.text) ?? 0;
    final unitCost = double.tryParse(_unitCostController.text) ?? 0.0;
    setState(() {
      _totalAmount = qty * unitCost;
    });
  }

  void _onSavePurchasePressed() {
    if (_formKey.currentState?.validate() ?? false) {
      final qty = int.parse(_quantityController.text);
      final unitCost = double.parse(_unitCostController.text);
      final sellingPrice = double.tryParse(_sellingPriceController.text);
      final taxPercentage =
          double.tryParse(_taxPercentageController.text) ?? 10.0;

      final partyName = _supplierNameController.text.trim();
      final itemName = _itemNameController.text.trim();
      final category = _categoryController.text.trim();
      final brand = _brandController.text.trim();

      final purchaseOrder = PurchaseOrder(
        id: '',
        partyId: _selectedPartyId ?? '',
        partyName: partyName,
        itemId: _selectedItemId ?? '',
        itemName: itemName,
        category: category,
        brand: brand,
        quantity: qty,
        unitCostPrice: unitCost,
        totalAmount: qty * unitCost,
        purchaseDate: DateTime.now(),
        sellingPrice: sellingPrice,
        taxPercentage: taxPercentage,
      );

      context.read<InventoryCubit>().submitPurchaseOrder(
        purchaseOrder: purchaseOrder,
      );
    }
  }

  final currencyFormatter = NumberFormat.currency(
    symbol: '\$',
    decimalDigits: 2,
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Record Stock Purchase')),
      body: BlocConsumer<InventoryCubit, InventoryCubitState>(
        listener: (context, state) {
          if(state.getPartiesStatus == BlocStatus.success)
            {
              print('Parties fetched: ${state.parties[0].name}');
            }
          if (state.submitPurchaseOrderStatus == BlocStatus.success) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.accent,
              ),
            );
            Navigator.pop(context, true);
          } else if (state.anyHasError) {
            print('error message: ${state.message}');
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error,
              ),
            );
          }
        },
        builder: (context, state) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Purchase Order Entry',
                        style: Theme.of(context).textTheme.titleLarge
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Log stock purchases from suppliers. Stock quantities will automatically update.',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Section 1: Supplier / Party Details
                      Text(
                        '1. Supplier Information',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 12),

                      //TODO: SUPPLIERS ARE NOT LOADED HERE.
                      //TODO: FIX , IT'S NOT WORKING!
                      if (state.parties.isNotEmpty) ...[
                        DropdownButtonFormField<String>(
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Select Existing Supplier',
                            prefixIcon: Icon(Icons.people_outline),
                          ),
                          initialValue: _selectedPartyId,
                          items: [
                            const DropdownMenuItem<String>(
                              value: null,
                              child: Text('-- Enter New Supplier Below --'),
                            ),
                            ...state.parties.map((s) {
                              return DropdownMenuItem<String>(
                                value: s.id,
                                child: Text(s.name),
                              );
                            }),
                          ],
                          onChanged: (val) {
                            setState(() {
                              _selectedPartyId = val;
                              if (val != null) {
                                final party = state.parties.firstWhere(
                                  (p) => p.id == val,
                                );

                                _supplierNameController.text = party.name;
                                _supplierPhoneController.text = party.phone??'';
                              }
                            });
                          },
                        ),
                        const SizedBox(height: 12),
                      ],

                      // New Supplier Form
                      TextFormField(
                        controller: _supplierNameController,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Supplier / Party Name',
                          prefixIcon: Icon(Icons.business_outlined),
                        ),
                        validator: (v) => v == null || v.trim().isEmpty
                            ? 'Enter supplier name'
                            : null,
                      ),
                      const SizedBox(height: 12),

                      // Supplier Phone Number
                      TextFormField(
                        controller: _supplierPhoneController,
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Supplier Phone Number (Optional)',
                          prefixIcon: Icon(Icons.phone_outlined),
                        ),
                      ),

                      const Divider(height: 32),

                      // Section 2: Item Details
                      Text(
                        '2. Item & Pricing Details',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 12),

                      if (state.stockItems.isNotEmpty) ...[
                        DropdownButtonFormField<String>(
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Select Existing Stock Item',
                            prefixIcon: Icon(Icons.inventory_2_outlined),
                          ),
                          initialValue: _selectedItemId,
                          selectedItemBuilder: (BuildContext context) {
                            return [
                              const Text('-- Enter New Item Below --'),
                              // For value: null
                              ...state.stockItems.map((item) {
                                return Text(
                                  '${item.name} (${item.quantity} in stock)',
                                  overflow: TextOverflow.ellipsis,
                                  // 👈 Forces "..." on screen if it's too long
                                  maxLines: 1,
                                );
                              }),
                            ];
                          },

                          items: [
                            const DropdownMenuItem<String>(
                              value: null,
                              child: Text('-- Enter New Item Below --'),
                            ),
                            ...state.stockItems.map((item) {
                              return DropdownMenuItem<String>(
                                value: item.id,
                                child: Text(
                                  '${item.name} (${item.quantity} in stock)',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              );
                            }),
                          ],
                          onChanged: (val) {
                            setState(() {
                              _selectedItemId = val;
                              if (val != null) {
                                final item = state.stockItems.firstWhere(
                                  (i) => i.id == val,
                                );
                                _itemNameController.text = item.name;
                                _categoryController.text = item.category;
                                _brandController.text = item.brand;
                                _quantityController.text = item.quantity
                                    .toString();
                                _unitCostController.text = item.costPrice
                                    .toStringAsFixed(2);
                                _sellingPriceController.text = item.sellingPrice
                                    .toStringAsFixed(2);
                                _taxPercentageController.text = item
                                    .taxPercentage
                                    .toStringAsFixed(1);
                                _recalculateTotal();
                              } else {
                                _taxPercentageController.text = '10';
                              }
                            });
                          },
                        ),
                        const SizedBox(height: 12),
                      ],
                      //Item Name
                      TextFormField(
                        controller: _itemNameController,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Item Name',
                          prefixIcon: Icon(Icons.label_outlined),
                        ),
                        validator: (v) => v == null || v.trim().isEmpty
                            ? 'Enter item name'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      //Brand Name
                      TextFormField(
                        controller: _brandController,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Brand - Company',
                          prefixIcon: Icon(Icons.branding_watermark_outlined),
                        ),
                        validator: (v) => v == null || v.trim().isEmpty
                            ? 'Enter Brand name'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      //Category Name
                      TextFormField(
                        controller: _categoryController,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Category',
                          prefixIcon: Icon(Icons.category_outlined),
                        ),
                        validator: (v) => v == null || v.trim().isEmpty
                            ? 'Enter Category'
                            : null,
                      ),
                      const SizedBox(height: 12),

                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _quantityController,
                              keyboardType: TextInputType.number,
                              textInputAction: TextInputAction.next,
                              onChanged: (_) => _recalculateTotal(),
                              decoration: const InputDecoration(
                                labelText: 'Quantity',
                                prefixIcon: Icon(Icons.format_list_numbered),
                              ),
                              validator: (v) {
                                if (v == null ||
                                    int.tryParse(v) == null ||
                                    int.parse(v) <= 0) {
                                  return 'Enter valid quantity';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _unitCostController,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              textInputAction: TextInputAction.next,
                              onChanged: (_) => _recalculateTotal(),
                              decoration: const InputDecoration(
                                labelText: 'Unit Cost (\$) ',
                                prefixIcon: Icon(Icons.attach_money),
                              ),
                              validator: (v) {
                                if (v == null ||
                                    double.tryParse(v) == null ||
                                    double.parse(v) <= 0) {
                                  return 'Enter cost price';
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _sellingPriceController,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              textInputAction: TextInputAction.next,
                              decoration: const InputDecoration(
                                labelText: 'Selling Price (\$)',
                                prefixIcon: Icon(Icons.sell_outlined),
                                hintText: 'Price for customers',
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _taxPercentageController,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              textInputAction: TextInputAction.done,
                              decoration: const InputDecoration(
                                labelText: 'Tax (%)',
                                prefixIcon: Icon(Icons.percent_outlined),
                                hintText: 'Default 10%',
                              ),
                              validator: (v) {
                                if (v == null ||
                                    double.tryParse(v) == null ||
                                    double.parse(v) < 0) {
                                  return 'Enter valid tax %';
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      // Total Calculation Banner
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Total Purchase Amount:',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 15,
                              ),
                            ),
                            Text(
                              currencyFormatter.format(_totalAmount),
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      state.submitPurchaseOrderStatus == BlocStatus.loading
                          ? const Center(child: CircularProgressIndicator())
                          : ElevatedButton.icon(
                              onPressed: _onSavePurchasePressed,
                              icon: const Icon(Icons.check_circle_outline),
                              label: const Text('Save Purchase & Update Stock'),
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                              ),
                            ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
