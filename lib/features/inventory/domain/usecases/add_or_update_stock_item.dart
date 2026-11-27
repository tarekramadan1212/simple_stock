import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/stock_item.dart';
import '../repositories/inventory_repository.dart';

class AddOrUpdateStockItemParams extends Equatable {
  final String tenantId;
  final StockItem item;

  const AddOrUpdateStockItemParams({
    required this.tenantId,
    required this.item,
  });

  @override
  List<Object?> get props => [tenantId, item];
}

class AddOrUpdateStockItem implements UseCase<StockItem, AddOrUpdateStockItemParams> {
  final InventoryRepository repository;

  AddOrUpdateStockItem(this.repository);

  @override
  Future<Either<Failure, StockItem>> call(AddOrUpdateStockItemParams params) async {
    return await repository.addOrUpdateStockItem(
      params.tenantId,
      params.item,
    );
  }
}
