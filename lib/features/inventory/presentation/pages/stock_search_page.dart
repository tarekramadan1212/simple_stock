import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../shared/state_management/bloc_status.dart';
import '../bloc/inventory_cubit.dart';
import '../bloc/inventory_state.dart';
import '../components/show_add_or_edit_item_dialog.dart';
import 'purchase_entry_page.dart';

class StockSearchPage extends StatefulWidget {

  const StockSearchPage({super.key});

  @override
  State<StockSearchPage> createState() => _StockSearchPageState();
}

class _StockSearchPageState extends State<StockSearchPage> {
  final TextEditingController _searchController = TextEditingController();
  static final _currencyFormatter = NumberFormat.currency(symbol: '\$', decimalDigits: 2);

  @override
  void initState() {
    super.initState();
    _loadItems();
  }
  Timer? _debounce;
  void _onSearchChanged(String value) {
    // Cancel any pending search from previous keystrokes
    _debounce?.cancel();

    // Schedule a new search only if the user pauses for 350ms
    _debounce = Timer(const Duration(milliseconds: 350), () {
      _loadItems();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadItems() async {
      context.read<InventoryCubit>().fetchStockItems(
            query: _searchController.text,
          );
  }


  @override
  Widget build(BuildContext context) {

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
                  builder: (context) => PurchaseEntryPage(),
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
        onPressed: () => showAddOrEditItemDialog(context: context),
        icon: const Icon(Icons.add),
        label: const Text('New Item'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: BlocConsumer<InventoryCubit, InventoryCubitState>(
        listener: (context, state) {
          if (state.saveStockItemStatus == BlocStatus.success) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.accent,
              ),
            );
            _loadItems();
          } else if (state.anyHasError) {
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
                  onChanged: (val) => _onSearchChanged(val),
                  decoration: InputDecoration(
                    hintText: 'Search stock items by name...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: ValueListenableBuilder<TextEditingValue>(
                      valueListenable: _searchController,
                      builder: (context, value, _) {
                        if (value.text.isEmpty) return const SizedBox.shrink();
                        return IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _debounce?.cancel(); // Cancel any pending search
                            _searchController.clear();
                            _loadItems(); // Reload full list immediately
                          },
                        );
                      },
                    ),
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
                child: _buildContent(context, state, _currencyFormatter),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildContent(
      BuildContext context,
      InventoryCubitState state,
      NumberFormat currencyFormatter,
      ) {
    if (state.getStockItemsStatus == BlocStatus.loading &&
        _searchController.text.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    // FIX 2: Explicit failure state with error message & retry button
    if (state.getStockItemsStatus == BlocStatus.error) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                size: 56,
                color: AppColors.error,
              ),
              const SizedBox(height: 12),
              Text(
                state.message.isNotEmpty
                    ? state.message
                    : 'Failed to load stock items.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _loadItems,
                icon: const Icon(Icons.refresh),
                label: const Text('Try Again'),
              ),
            ],
          ),
        ),
      );
    }

    if (state.getStockItemsStatus == BlocStatus.success) {
      final items = state.stockItems;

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
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () => showAddOrEditItemDialog(context: context),
                icon: const Icon(Icons.add),
                label: const Text('Add First Item'),
              ),
            ],
          ),
        );
      }

      return RefreshIndicator(
        onRefresh: _loadItems,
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
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(width: 8),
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
                              color:
                              isLowStock ? AppColors.error : AppColors.accent,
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
                                color: isLowStock
                                    ? AppColors.error
                                    : AppColors.accent,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${item.quantity} in stock',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: isLowStock
                                      ? AppColors.error
                                      : AppColors.accent,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 20),

                    // FIX 1: Overflow-safe bottom row
                    Row(
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              Expanded(
                                child: _MetricColumn(
                                  label: 'Cost Price',
                                  value: _currencyFormatter.format(item.costPrice),
                                  valueColor: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: _MetricColumn(
                                  label: 'Selling Price',
                                  value:
                                  _currencyFormatter.format(item.sellingPrice),
                                  valueColor: AppColors.primary,
                                  isBold: true,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: _MetricColumn(
                                  label: 'Tax Rate',
                                  value:
                                  '${item.taxPercentage.toStringAsFixed(1)}%',
                                  valueColor: AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 4),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              icon: const Icon(
                                Icons.shopping_bag_outlined,
                                color: AppColors.accent,
                              ),
                              tooltip: 'Record Purchase',
                              onPressed: () async {
                                final res = await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => PurchaseEntryPage(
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
                              visualDensity: VisualDensity.compact,
                              icon: const Icon(
                                Icons.edit_outlined,
                                color: AppColors.primary,
                              ),
                              tooltip: 'Edit Item',
                              onPressed: () => showAddOrEditItemDialog(item: item, context: context),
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
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12.0),
        child: ElevatedButton.icon(
          onPressed: _loadItems,
          icon: const Icon(Icons.refresh),
          label: const Text('Load Stock Items'),
        ),
      ),
    );
  }
 }


class _MetricColumn extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;
  final bool isBold;

  const _MetricColumn({
    required this.label,
    required this.value,
    required this.valueColor,
    this.isBold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}

