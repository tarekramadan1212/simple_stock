import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/app_colors.dart';
import '../../domain/entities/stock_item.dart';
import '../bloc/inventory_cubit.dart';
import '../bloc/inventory_state.dart';
import 'purchase_entry_page.dart';

class StockSearchPage extends StatefulWidget {
  final String? tenantId;

  const StockSearchPage({super.key, this.tenantId});

  @override
  State<StockSearchPage> createState() => _StockSearchPageState();
}

class _StockSearchPageState extends State<StockSearchPage> {
  final TextEditingController _searchController = TextEditingController();
  late String _activeTenantId;

  @override
  void initState() {
    super.initState();
    _activeTenantId = widget.tenantId ?? FirebaseAuth.instance.currentUser?.uid ?? '';
    _loadItems();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _loadItems() {
    if (_activeTenantId.isNotEmpty) {
      context.read<InventoryCubit>().fetchStockItems(
            _activeTenantId,
            query: _searchController.text,
          );
    }
  }

  void _showAddOrEditItemDialog([StockItem? item]) {
    final nameController = TextEditingController(text: item?.name ?? '');
    final costPriceController = TextEditingController(
      text: item != null ? item.costPrice.toStringAsFixed(2) : '',
    );
    final sellingPriceController = TextEditingController(
      text: item != null ? item.sellingPrice.toStringAsFixed(2) : '',
    );
    final quantityController = TextEditingController(
      text: item != null ? item.quantity.toString() : '0',
    );
    final taxPercentageController = TextEditingController(
      text: item != null ? item.taxPercentage.toStringAsFixed(1) : '10.0',
    );
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(item == null ? 'Add New Stock Item' : 'Edit Stock Item'),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'Item Name',
                      prefixIcon: Icon(Icons.inventory_2_outlined),
                    ),
                    validator: (v) => v == null || v.trim().isEmpty ? 'Enter item name' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: costPriceController,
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
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (formKey.currentState?.validate() ?? false) {
                  final newItem = StockItem(
                    id: item?.id ?? '',
                    name: nameController.text.trim(),
                    costPrice: double.parse(costPriceController.text),
                    sellingPrice: double.parse(sellingPriceController.text),
                    quantity: int.parse(quantityController.text),
                    taxPercentage: double.parse(taxPercentageController.text),
                    updatedAt: DateTime.now(),
                  );
                  Navigator.pop(dialogContext);
                  context.read<InventoryCubit>().saveStockItem(_activeTenantId, newItem);
                }
              },
              child: const Text('Save Item'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormatter = NumberFormat.currency(symbol: '\$', decimalDigits: 2);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventory & Stock'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_business_outlined),
            tooltip: 'Add Purchase Entry',
            onPressed: () async {
              final res = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => PurchaseEntryPage(tenantId: _activeTenantId),
                ),
              );
              if (res == true) {
                _loadItems();
              }
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddOrEditItemDialog(),
        icon: const Icon(Icons.add),
        label: const Text('New Item'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: BlocConsumer<InventoryCubit, InventoryState>(
        listener: (context, state) {
          if (state is StockItemSavedSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.accent,
              ),
            );
            _loadItems();
          } else if (state is InventoryError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error,
              ),
            );
          }
        },
        builder: (context, state) {
          return Column(
            children: [
              // Search Bar Header
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: TextField(
                  controller: _searchController,
                  onChanged: (val) => _loadItems(),
                  decoration: InputDecoration(
                    hintText: 'Search stock items by name...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              _loadItems();
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                  ),
                ),
              ),

              // Content Area
              Expanded(
                child: _buildContent(context, state, currencyFormatter),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    InventoryState state,
    NumberFormat currencyFormatter,
  ) {
    if (state is InventoryLoading && _searchController.text.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state is StockItemsLoaded) {
      final items = state.items;

      if (items.isEmpty) {
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.inventory_2_outlined,
                size: 64,
                color: AppColors.textSecondary,
              ),
              const SizedBox(height: 16),
              Text(
                _searchController.text.isNotEmpty
                    ? 'No items found matching "${_searchController.text}"'
                    : 'No stock items added yet.',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppColors.textSecondary,
                    ),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 11.0),
                child: ElevatedButton.icon(
                  onPressed: () => _showAddOrEditItemDialog(),
                  icon: const Icon(Icons.add),
                  label: const Text('Add First Item'),
                ),
              ),
            ],
          ),
        );
      }

      return RefreshIndicator(
        onRefresh: () async => _loadItems(),
        child: ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          itemCount: items.length,
          itemBuilder: (context, index) {
            final item = items[index];
            final isLowStock = item.quantity <= 5;

            return Card(
              elevation: 2,
              margin: const EdgeInsets.only(bottom: 12.0),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.name,
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: isLowStock
                                ? AppColors.error.withValues(alpha: 0.1)
                                : AppColors.accent.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isLowStock ? AppColors.error : AppColors.accent,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                isLowStock
                                    ? Icons.warning_amber_rounded
                                    : Icons.check_circle_outline,
                                size: 14,
                                color: isLowStock ? AppColors.error : AppColors.accent,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${item.quantity} in stock',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: isLowStock ? AppColors.error : AppColors.accent,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Cost Price',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            Text(
                              currencyFormatter.format(item.costPrice),
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Selling Price',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            Text(
                              currencyFormatter.format(item.sellingPrice),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Tax Rate',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            Text(
                              '${item.taxPercentage.toStringAsFixed(1)}%',
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.shopping_bag_outlined, color: AppColors.accent),
                              tooltip: 'Record Purchase',
                              onPressed: () async {
                                final res = await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => PurchaseEntryPage(
                                      tenantId: _activeTenantId,
                                      preselectedItemName: item.name,
                                      preselectedItemId: item.id,
                                      unitCostPrice: item.costPrice,
                                    ),
                                  ),
                                );
                                if (res == true) {
                                  _loadItems();
                                }
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.edit_outlined, color: AppColors.primary),
                              tooltip: 'Edit Item',
                              onPressed: () => _showAddOrEditItemDialog(item),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      );
    }

    return Center(
      child: ElevatedButton.icon(
        onPressed: _loadItems,
        icon: const Icon(Icons.refresh),
        label: const Text('Load Stock Items'),
      ),
    );
  }
}
