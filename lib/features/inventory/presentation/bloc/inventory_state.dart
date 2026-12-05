import 'package:equatable/equatable.dart';
import 'package:simple_stock/shared/state_management/bloc_status.dart';

import '../../domain/entities/party.dart';
import '../../domain/entities/purchase_order.dart';
import '../../domain/entities/stock_item.dart';

class InventoryCubitState extends Equatable {
  final BlocStatus initialState;
  final String message;
  final List<StockItem> stockItems;
  final BlocStatus getStockItemsStatus;
  final List<Party> parties;
  final BlocStatus getPartiesStatus;
  final BlocStatus saveStockItemStatus;
  final BlocStatus savePartyStatus;
  final BlocStatus submitPurchaseOrderStatus;
  final PurchaseOrder? savedOrder;
  final List<PurchaseOrder> partyTransactions;
  final BlocStatus getPartyTransactionsStatus;

  const InventoryCubitState({
    this.initialState = BlocStatus.initial,
    this.message = '',
    this.stockItems = const [],
    this.getStockItemsStatus = BlocStatus.initial,
    this.parties = const [],
    this.getPartiesStatus = BlocStatus.initial,
    this.saveStockItemStatus = BlocStatus.initial,
    this.savePartyStatus = BlocStatus.initial,
    this.submitPurchaseOrderStatus = BlocStatus.initial,
    this.savedOrder,
    this.partyTransactions = const [],
    this.getPartyTransactionsStatus = BlocStatus.initial,
  });

  bool get anyHasError =>
      getStockItemsStatus == BlocStatus.error ||
      getPartiesStatus == BlocStatus.error ||
      saveStockItemStatus == BlocStatus.error ||
      savePartyStatus == BlocStatus.error ||
      submitPurchaseOrderStatus == BlocStatus.error ||
      getPartyTransactionsStatus == BlocStatus.error;


  InventoryCubitState copyWith({
    BlocStatus? initialState,
    String? message,
    List<StockItem>? stockItems,
    BlocStatus? getStockItemsStatus,
    List<Party>? parties,
    BlocStatus? getPartiesStatus,
    BlocStatus? submitPurchaseOrderStatus,
    BlocStatus? saveStockItemStatus,
    BlocStatus? savePartyStatus,
    PurchaseOrder? savedOrder,
    List<PurchaseOrder>? partyTransactions,
    BlocStatus? getPartyTransactionsStatus,
  }) {
    return InventoryCubitState(
      initialState: initialState ?? this.initialState,
      message: message ?? this.message,
      stockItems: stockItems ?? this.stockItems,
      getStockItemsStatus: getStockItemsStatus ?? this.getStockItemsStatus,
      parties: parties ?? this.parties,
      getPartiesStatus: getPartiesStatus ?? this.getPartiesStatus,
      submitPurchaseOrderStatus:
          submitPurchaseOrderStatus ?? this.submitPurchaseOrderStatus,
      saveStockItemStatus: saveStockItemStatus ?? this.saveStockItemStatus,
      savePartyStatus: savePartyStatus ?? this.savePartyStatus,
      savedOrder: savedOrder ?? this.savedOrder,
      partyTransactions: partyTransactions ?? this.partyTransactions,
      getPartyTransactionsStatus:
          getPartyTransactionsStatus ?? this.getPartyTransactionsStatus,
    );
  }

  @override
  List<Object?> get props => [
    initialState,
    message,
    stockItems,
    getStockItemsStatus,
    parties,
    getPartiesStatus,
    submitPurchaseOrderStatus,
    saveStockItemStatus,
    savePartyStatus,
    savedOrder,
    partyTransactions,
    getPartyTransactionsStatus,
  ];
}

