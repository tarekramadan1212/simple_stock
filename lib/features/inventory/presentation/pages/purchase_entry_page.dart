import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_colors.dart';
import '../../domain/entities/party.dart';
import '../../domain/entities/purchase_order.dart';
import '../../domain/entities/stock_item.dart';
import '../bloc/inventory_cubit.dart';
import '../bloc/inventory_state.dart';

class PurchaseEntryPage extends StatefulWidget {
  final String? tenantId;
  final String? preselectedItemId;
  final String? preselectedItemName;
  final double? unitCostPrice;

  const PurchaseEntryPage({
    super.key,
    this.tenantId,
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
  final _quantityController = TextEditingController(text: '1');
  final _unitCostController = TextEditingController();
  final _sellingPriceController = TextEditingController();
  final _taxPercentageController = TextEditingController(text: '10');

  late String _activeTenantId;

  List<StockItem> _stockItems = [];
  List<Party> _suppliers = [];

  String? _selectedItemId;
  String? _selectedPartyId;

  double _totalAmount = 0.0;

  @override
  void initState() {
    super.initState();
    _activeTenantId =
        widget.tenantId ?? FirebaseAuth.instance.currentUser?.uid ?? '';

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
    _quantityController.dispose();
    _unitCostController.dispose();
    _sellingPriceController.dispose();
    _taxPercentageController.dispose();
    super.dispose();
  }

  void _fetchExistingData() async {
    if (_activeTenantId.isNotEmpty) {
      final cubit = context.read<InventoryCubit>();
      await cubit.fetchParties(_activeTenantId, type: 'SUPPLIER');
      await cubit.fetchStockItems(_activeTenantId);
    }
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
      final taxPercentage = double.tryParse(_taxPercentageController.text) ?? 10.0;

      final partyName = _supplierNameController.text.trim();
      final itemName = _itemNameController.text.trim();

      final purchaseOrder = PurchaseOrder(
        id: '',
        partyId: _selectedPartyId ?? '',
        partyName: partyName,
        itemId: _selectedItemId ?? '',
        itemName: itemName,
        quantity: qty,
        unitCostPrice: unitCost,
        totalAmount: qty * unitCost,
        purchaseDate: DateTime.now(),
      );

      context.read<InventoryCubit>().submitPurchaseOrder(
        tenantId: _activeTenantId,
        purchaseOrder: purchaseOrder,
        sellingPrice: sellingPrice,
        taxPercentage: taxPercentage,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormatter = NumberFormat.currency(
      symbol: '\$',
      decimalDigits: 2,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Record Stock Purchase')),
      body: BlocListener<InventoryCubit, InventoryState>(
        listener: (context, state) {
          if (state is PartiesLoaded) {
            setState(() {
              _suppliers = state.parties;
            });
          } else if (state is StockItemsLoaded) {
            setState(() {
              _stockItems = state.items;
            });
          } else if (state is PurchaseOrderSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.accent,
              ),
            );
            Navigator.pop(context, true);
          } else if (state is InventoryError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error,
              ),
            );
          }
        },
        child: SingleChildScrollView(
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
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),

                    if (_suppliers.isNotEmpty) ...[
                      DropdownButtonFormField<String>(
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
                          ..._suppliers.map((s) {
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
                              final party = _suppliers.firstWhere(
                                (p) => p.id == val,
                              );
                              _supplierNameController.text = party.name;
                              _supplierPhoneController.text = party.phone;
                            }
                          });
                        },
                      ),
                      const SizedBox(height: 12),
                    ],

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
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),

                    if (_stockItems.isNotEmpty) ...[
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
                            ..._stockItems.map((item) {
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
                          ..._stockItems.map((item) {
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
                              final item = _stockItems.firstWhere(
                                (i) => i.id == val,
                              );
                              _itemNameController.text = item.name;
                              _unitCostController.text = item.costPrice
                                  .toStringAsFixed(2);
                              _sellingPriceController.text = item.sellingPrice
                                  .toStringAsFixed(2);
                              _taxPercentageController.text = item.taxPercentage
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
                            keyboardType: const TextInputType.numberWithOptions(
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
                            keyboardType: const TextInputType.numberWithOptions(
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
                            keyboardType: const TextInputType.numberWithOptions(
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

                    BlocBuilder<InventoryCubit, InventoryState>(
                      builder: (context, state) {
                        if (state is InventoryLoading) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }
                        return ElevatedButton.icon(
                          onPressed: _onSavePurchasePressed,
                          icon: const Icon(Icons.check_circle_outline),
                          label: const Text('Save Purchase & Update Stock'),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
