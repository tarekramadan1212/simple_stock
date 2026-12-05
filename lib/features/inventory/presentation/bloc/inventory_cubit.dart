import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../shared/state_management/bloc_status.dart';
import '../../../auth_license/domain/usecases/get_current_user_id.dart';
import '../../domain/entities/purchase_order.dart';
import '../../domain/entities/stock_item.dart';
import '../../domain/usecases/add_or_update_stock_item.dart';
import '../../domain/usecases/add_purchase_order.dart';
import '../../domain/usecases/get_parties.dart';
import '../../domain/usecases/get_party_transactions.dart';
import '../../domain/usecases/get_stock_items.dart';
import '../../domain/usecases/add_or_update_party.dart';
import '../../domain/entities/party.dart';
import 'inventory_state.dart';

class InventoryCubit extends Cubit<InventoryCubitState> {
  final GetStockItems getStockItems;
  final AddOrUpdateStockItem addOrUpdateStockItem;
  final GetParties getParties;
  final AddOrUpdateParty addOrUpdateParty;
  final AddPurchaseOrder addPurchaseOrder;
  final GetPartyTransactions getPartyTransactions;
  final GetCurrentUserId tenantId;

  InventoryCubit({
    required this.getStockItems,
    required this.addOrUpdateStockItem,
    required this.getParties,
    required this.addOrUpdateParty,
    required this.addPurchaseOrder,
    required this.getPartyTransactions,
    required this.tenantId,
  }) : super(InventoryCubitState());

  Future<void> fetchStockItems({String? query}) async {
    emit(state.copyWith(getStockItemsStatus: BlocStatus.loading));
    final result = await getStockItems(
      GetStockItemsParams(tenantId: tenantId(), query: query),
    );

    result.fold(
      (failure) => emit(
        state.copyWith(
          message: failure.message,
          getStockItemsStatus: BlocStatus.error,
        ),
      ),
      (items) => emit(
        state.copyWith(
          stockItems: items,
          getStockItemsStatus: BlocStatus.success,
        ),
      ),
    );
  }

  Future<void> fetchParties({String? type}) async {
    emit(state.copyWith(getPartiesStatus: BlocStatus.loading));
    final result = await getParties(
      GetPartiesParams(tenantId: tenantId(), type: type),
    );

    result.fold(
      (failure) => emit(
        state.copyWith(
          message: failure.message,
          getPartiesStatus: BlocStatus.error,
        ),
      ),
      (parties) => emit(
        state.copyWith(parties: parties, getPartiesStatus: BlocStatus.success),
      ),
    );
  }

  Future<void> fetchPartyTransactions(String partyId) async {
    emit(state.copyWith(getPartyTransactionsStatus: BlocStatus.loading, partyTransactions: []));
    final result = await getPartyTransactions(
      GetPartyTransactionsParams(tenantId: tenantId(), partyId: partyId),
    );

    result.fold(
      (failure) => emit(
        state.copyWith(
          message: failure.message,
          getPartyTransactionsStatus: BlocStatus.error,
        ),
      ),
      (transactions) => emit(
        state.copyWith(
          partyTransactions: transactions,
          getPartyTransactionsStatus: BlocStatus.success,
        ),
      ),
    );
  }

  Future<void> saveStockItem(StockItem item) async {
    emit(state.copyWith(saveStockItemStatus: BlocStatus.loading));
    final result = await addOrUpdateStockItem(
      AddOrUpdateStockItemParams(tenantId: tenantId(), item: item),
    );

    result.fold(
      (failure) => emit(
        state.copyWith(
          message: failure.message,
          saveStockItemStatus: BlocStatus.error,
        ),
      ),
      (savedItem) => emit(
        state.copyWith(
          message: 'Stock item saved successfully!',
          saveStockItemStatus: BlocStatus.success,
          stockItems: List.of(state.stockItems)..add(savedItem),
        ),
      ),
    );
  }

  Future<void> saveParty(Party party) async {
    emit(state.copyWith(savePartyStatus: BlocStatus.loading));
    final result = await addOrUpdateParty(
      AddOrUpdatePartyParams(tenantId: tenantId(), party: party),
    );

    result.fold(
      (failure) => emit(
        state.copyWith(
          message: failure.message,
          savePartyStatus: BlocStatus.error,
        ),
      ),
      (savedParty) {
        final updatedList = List<Party>.from(state.parties);
        final index = updatedList.indexWhere((p) => p.id == savedParty.id);
        if (index >= 0) {
          updatedList[index] = savedParty;
        } else {
          updatedList.add(savedParty);
        }
        updatedList.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
        emit(
          state.copyWith(
            message: 'Party saved successfully!',
            savePartyStatus: BlocStatus.success,
            parties: updatedList,
          ),
        );
      },
    );
  }

  Future<void> submitPurchaseOrder({
    required PurchaseOrder purchaseOrder,
  }) async
  {
    emit(state.copyWith(submitPurchaseOrderStatus: BlocStatus.loading));
    final result = await addPurchaseOrder(
      AddPurchaseOrderParams(
        tenantId: tenantId(),
        purchaseOrder: purchaseOrder,
      ),
    );

    result.fold(
      (failure) => emit(
        state.copyWith(
          message: failure.message,
          submitPurchaseOrderStatus: BlocStatus.error,
        ),
      ),
      (savedOrder) => emit(
        state.copyWith(
          message: 'Purchase recorded successfully!',
          submitPurchaseOrderStatus: BlocStatus.success,
          savedOrder: savedOrder,
        ),
      ),
    );
  }
}
