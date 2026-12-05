import 'package:dartz/dartz.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/party.dart';
import '../../domain/entities/purchase_order.dart';
import '../../domain/entities/stock_item.dart';
import '../../domain/repositories/inventory_repository.dart';
import '../datasources/inventory_remote_data_source.dart';
import '../models/purchase_order_model.dart';
import '../models/stock_item_model.dart';
import '../models/party_model.dart';

class InventoryRepositoryImpl implements InventoryRepository {
  final InventoryRemoteDataSource remoteDataSource;

  InventoryRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<StockItem>>> getStockItems(
    String tenantId, {
    String? query,
  }) async
  {
    try {
      final items = await remoteDataSource.getStockItems(tenantId, query: query);
      return Right(items);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, StockItem>> addOrUpdateStockItem(
    String tenantId,
    StockItem item,
  ) async
  {
    try {
      final model = StockItemModel.fromEntity(item);
      final savedModel = await remoteDataSource.addOrUpdateStockItem(tenantId, model);
      return Right(savedModel);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Party>>> getParties(
    String tenantId, {
    String? type,
  }) async {
    try {
      final parties = await remoteDataSource.getParties(tenantId, type: type);
      return Right(parties);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Party>> addOrUpdateParty(
    String tenantId,
    Party party,
  ) async {
    try {
      final model = PartyModel.fromEntity(party);
      final savedParty = await remoteDataSource.addOrUpdateParty(tenantId, model);
      return Right(savedParty);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, PurchaseOrder>> addPurchaseOrder(
    String tenantId,
    PurchaseOrder purchaseOrder) async {
    try {
      final model = PurchaseOrderModel.fromEntity(purchaseOrder);
      final savedOrder = await remoteDataSource.addPurchaseOrder(
        tenantId,
        model,
      );
      return Right(savedOrder);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<PurchaseOrder>>> getPartyTransactions({
    required String tenantId,
    required String partyId,
  }) async {
    try {
      final transactions = await remoteDataSource.getPartyTransactions(
        tenantId: tenantId,
        partyId: partyId,
      );
      return Right(transactions);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
