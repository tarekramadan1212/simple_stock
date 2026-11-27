import 'package:equatable/equatable.dart';
import '../../domain/entities/party.dart';
import '../../domain/entities/purchase_order.dart';
import '../../domain/entities/stock_item.dart';

abstract class InventoryState extends Equatable {
  const InventoryState();

  @override
  List<Object?> get props => [];
}

class InventoryInitial extends InventoryState {}

class InventoryLoading extends InventoryState {}

class StockItemsLoaded extends InventoryState {
  final List<StockItem> items;
  final String searchQuery;

  const StockItemsLoaded({
    required this.items,
    this.searchQuery = '',
  });

  @override
  List<Object?> get props => [items, searchQuery];
}

class PartiesLoaded extends InventoryState {
  final List<Party> parties;

  const PartiesLoaded(this.parties);

  @override
  List<Object?> get props => [parties];
}

class PurchaseOrderSuccess extends InventoryState {
  final PurchaseOrder purchaseOrder;
  final String message;

  const PurchaseOrderSuccess(
    this.purchaseOrder, [
    this.message = 'Purchase recorded successfully!',
  ]);

  @override
  List<Object?> get props => [purchaseOrder, message];
}

class StockItemSavedSuccess extends InventoryState {
  final StockItem item;
  final String message;

  const StockItemSavedSuccess(
    this.item, [
    this.message = 'Stock item saved successfully!',
  ]);

  @override
  List<Object?> get props => [item, message];
}

class InventoryError extends InventoryState {
  final String message;

  const InventoryError(this.message);

  @override
  List<Object?> get props => [message];
}
