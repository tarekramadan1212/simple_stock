import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/utils/pdf_generator.dart';
import '../../../auth_license/domain/entities/shop_profile.dart';
import '../entities/invoice.dart';

abstract class InvoiceRepository {
  Future<Either<Failure, Invoice>> createInvoice(
    String tenantId,
    Invoice invoice,
  );
  Future<Either<Failure,String>> uploadInvoicePdf({
    required Invoice invoice,
    required ShopProfile shopProfile,
    required PdfGenerator pdfGenerator,
  });
  Future<Either<Failure, List<Invoice>>> getInvoices(
    String tenantId,
  );
}
