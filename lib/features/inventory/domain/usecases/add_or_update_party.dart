import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/party.dart';
import '../repositories/inventory_repository.dart';

class AddOrUpdatePartyParams extends Equatable {
  final String tenantId;
  final Party party;

  const AddOrUpdatePartyParams({
    required this.tenantId,
    required this.party,
  });

  @override
  List<Object?> get props => [tenantId, party];
}

class AddOrUpdateParty implements UseCase<Party, AddOrUpdatePartyParams> {
  final InventoryRepository repository;

  AddOrUpdateParty(this.repository);

  @override
  Future<Either<Failure, Party>> call(AddOrUpdatePartyParams params) async {
    return await repository.addOrUpdateParty(params.tenantId, params.party);
  }
}
