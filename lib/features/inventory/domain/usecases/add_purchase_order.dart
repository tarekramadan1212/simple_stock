import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/purchase_order.dart';
import '../repositories/inventory_repository.dart';

class AddPurchaseOrderParams extends Equatable {
  final String tenantId;
  final PurchaseOrder purchaseOrder;

  const AddPurchaseOrderParams({
    required this.tenantId,
    required this.purchaseOrder,
  });

  @override
  List<Object?> get props => [tenantId, purchaseOrder];
}

class AddPurchaseOrder implements UseCase<PurchaseOrder, AddPurchaseOrderParams> {
  final InventoryRepository repository;

  AddPurchaseOrder(this.repository);

  @override
  Future<Either<Failure, PurchaseOrder>> call(AddPurchaseOrderParams params) async {
    return await repository.addPurchaseOrder(
      params.tenantId,
      params.purchaseOrder,
    );
  }
}
