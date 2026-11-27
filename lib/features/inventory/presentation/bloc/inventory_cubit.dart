import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/purchase_order.dart';
import '../../domain/entities/stock_item.dart';
import '../../domain/usecases/add_or_update_stock_item.dart';
import '../../domain/usecases/add_purchase_order.dart';
import '../../domain/usecases/get_parties.dart';
import '../../domain/usecases/get_stock_items.dart';
import 'inventory_state.dart';

class InventoryCubit extends Cubit<InventoryState> {
  final GetStockItems getStockItems;
  final AddOrUpdateStockItem addOrUpdateStockItem;
  final GetParties getParties;
  final AddPurchaseOrder addPurchaseOrder;

  InventoryCubit({
    required this.getStockItems,
    required this.addOrUpdateStockItem,
    required this.getParties,
    required this.addPurchaseOrder,
  }) : super(InventoryInitial());

  Future<void> fetchStockItems(String tenantId, {String? query}) async {
    emit(InventoryLoading());
    final result = await getStockItems(
      GetStockItemsParams(tenantId: tenantId, query: query),
    );

    result.fold(
      (failure) => emit(InventoryError(failure.message)),
      (items) => emit(StockItemsLoaded(items: items, searchQuery: query ?? '')),
    );
  }

  Future<void> fetchParties(String tenantId, {String? type}) async {
    final result = await getParties(
      GetPartiesParams(tenantId: tenantId, type: type),
    );

    result.fold(
      (failure) => emit(InventoryError(failure.message)),
      (parties) => emit(PartiesLoaded(parties)),
    );
  }

  Future<void> saveStockItem(String tenantId, StockItem item) async {
    emit(InventoryLoading());
    final result = await addOrUpdateStockItem(
      AddOrUpdateStockItemParams(tenantId: tenantId, item: item),
    );

    result.fold(
      (failure) => emit(InventoryError(failure.message)),
      (savedItem) => emit(StockItemSavedSuccess(savedItem)),
    );
  }

  Future<void> submitPurchaseOrder({
    required String tenantId,
    required PurchaseOrder purchaseOrder,
    double? sellingPrice,
    double? taxPercentage,
  }) async {
    emit(InventoryLoading());
    final result = await addPurchaseOrder(
      AddPurchaseOrderParams(
        tenantId: tenantId,
        purchaseOrder: purchaseOrder,
        sellingPrice: sellingPrice,
        taxPercentage: taxPercentage,
      ),
    );

    result.fold(
      (failure) => emit(InventoryError(failure.message)),
      (savedOrder) => emit(PurchaseOrderSuccess(savedOrder)),
    );
  }
}
