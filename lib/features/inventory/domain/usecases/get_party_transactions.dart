import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:simple_stock/core/errors/failures.dart';
import 'package:simple_stock/core/usecases/usecase.dart';

import '../entities/purchase_order.dart';
import '../repositories/inventory_repository.dart';

class GetPartyTransactionsParams extends Equatable{
  final String tenantId;
  final String partyId;
  const GetPartyTransactionsParams({
    required this.tenantId,
    required this.partyId,
  });
  @override
  List<Object?> get props => [tenantId, partyId];
}


class GetPartyTransactions extends UseCase<List<PurchaseOrder>, GetPartyTransactionsParams>
{
  final InventoryRepository repository;
  GetPartyTransactions(this.repository);

  @override
  Future<Either<Failure, List<PurchaseOrder>>> call(GetPartyTransactionsParams params)async
  {
    return await repository.getPartyTransactions(
      tenantId: params.tenantId,
      partyId: params.partyId,
    );
  }

}