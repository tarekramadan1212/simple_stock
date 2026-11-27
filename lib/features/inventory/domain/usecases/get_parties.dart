import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/party.dart';
import '../repositories/inventory_repository.dart';

class GetPartiesParams extends Equatable {
  final String tenantId;
  final String? type;

  const GetPartiesParams({
    required this.tenantId,
    this.type,
  });

  @override
  List<Object?> get props => [tenantId, type];
}

class GetParties implements UseCase<List<Party>, GetPartiesParams> {
  final InventoryRepository repository;

  GetParties(this.repository);

  @override
  Future<Either<Failure, List<Party>>> call(GetPartiesParams params) async {
    return await repository.getParties(
      params.tenantId,
      type: params.type,
    );
  }
}
