import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../entities/party.dart';
import '../entities/purchase_order.dart';
import '../entities/stock_item.dart';

abstract class InventoryRepository {
  Future<Either<Failure, List<StockItem>>> getStockItems(
    String tenantId, {
    String? query,
  });

  Future<Either<Failure, StockItem>> addOrUpdateStockItem(
    String tenantId,
    StockItem item,
  );

  Future<Either<Failure, List<Party>>> getParties(
    String tenantId, {
    String? type,
  });

  Future<Either<Failure, List<PurchaseOrder>>> getPartyTransactions({
    required String tenantId,
    required String partyId,
  });

  Future<Either<Failure, Party>> addOrUpdateParty(String tenantId, Party party);

  Future<Either<Failure, PurchaseOrder>> addPurchaseOrder(
    String tenantId,
    PurchaseOrder purchaseOrder,
  );
}
