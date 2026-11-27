import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/stock_item.dart';
import '../repositories/inventory_repository.dart';

class GetStockItemsParams extends Equatable {
  final String tenantId;
  final String? query;

  const GetStockItemsParams({
    required this.tenantId,
    this.query,
  });

  @override
  List<Object?> get props => [tenantId, query];
}

class GetStockItems implements UseCase<List<StockItem>, GetStockItemsParams> {
  final InventoryRepository repository;

  GetStockItems(this.repository);

  @override
  Future<Either<Failure, List<StockItem>>> call(GetStockItemsParams params) async {
    return await repository.getStockItems(
      params.tenantId,
      query: params.query,
    );
  }
}
