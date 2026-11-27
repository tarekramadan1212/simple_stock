import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/invoice.dart';
import '../repositories/invoice_repository.dart';

class GetInvoicesParams extends Equatable {
  final String tenantId;

  const GetInvoicesParams({required this.tenantId});

  @override
  List<Object?> get props => [tenantId];
}

class GetInvoices implements UseCase<List<Invoice>, GetInvoicesParams> {
  final InvoiceRepository repository;

  GetInvoices(this.repository);

  @override
  Future<Either<Failure, List<Invoice>>> call(GetInvoicesParams params) async {
    return await repository.getInvoices(params.tenantId);
  }
}
