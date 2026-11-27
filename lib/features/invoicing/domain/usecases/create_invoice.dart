import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/invoice.dart';
import '../repositories/invoice_repository.dart';

class CreateInvoiceParams extends Equatable {
  final String tenantId;
  final Invoice invoice;

  const CreateInvoiceParams({
    required this.tenantId,
    required this.invoice,
  });

  @override
  List<Object?> get props => [tenantId, invoice];
}

class CreateInvoice implements UseCase<Invoice, CreateInvoiceParams> {
  final InvoiceRepository repository;

  CreateInvoice(this.repository);

  @override
  Future<Either<Failure, Invoice>> call(CreateInvoiceParams params) async {
    return await repository.createInvoice(
      params.tenantId,
      params.invoice,
    );
  }
}
