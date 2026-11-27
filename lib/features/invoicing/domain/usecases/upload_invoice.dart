import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:simple_stock/core/errors/failures.dart';
import 'package:simple_stock/core/usecases/usecase.dart';

import '../../../../core/utils/pdf_generator.dart';
import '../../../auth_license/domain/entities/shop_profile.dart';
import '../entities/invoice.dart';
import '../repositories/invoice_repository.dart';

class UploadInvoiceParams extends Equatable {
  final Invoice invoice;
  final ShopProfile shopProfile;
  final PdfGenerator pdfGenerator;

  const UploadInvoiceParams({
    required this.invoice,
    required this.shopProfile,
    required this.pdfGenerator,
  });

  @override
  List<Object?> get props => [invoice, shopProfile, pdfGenerator];
}

class UploadInvoice extends UseCase<String, UploadInvoiceParams> {
  final InvoiceRepository repository;

  UploadInvoice({required this.repository});

  @override
  Future<Either<Failure, String>> call(UploadInvoiceParams params) async {
    return await repository.uploadInvoicePdf(
      invoice: params.invoice,
      shopProfile: params.shopProfile,
      pdfGenerator: params.pdfGenerator,
    );
  }
}


