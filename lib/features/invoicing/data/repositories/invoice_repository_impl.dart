import 'package:dartz/dartz.dart';
import 'package:simple_stock/core/utils/pdf_generator.dart';
import 'package:simple_stock/features/auth_license/domain/entities/shop_profile.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../auth_license/data/models/shop_profile_model.dart';
import '../../domain/entities/invoice.dart';
import '../../domain/repositories/invoice_repository.dart';
import '../datasources/invoice_remote_data_source.dart';
import '../models/invoice_model.dart';

class InvoiceRepositoryImpl implements InvoiceRepository {
  final InvoiceRemoteDataSource remoteDataSource;

  InvoiceRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, Invoice>> createInvoice(
    String tenantId,
    Invoice invoice,
  ) async {
    try {
      final model = InvoiceModel.fromEntity(invoice);
      final savedModel = await remoteDataSource.createInvoice(tenantId, model);
      return Right(savedModel);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Invoice>>> getInvoices(String tenantId) async {
    try {
      final models = await remoteDataSource.getInvoices(tenantId);
      return Right(models);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, String>> uploadInvoicePdf({
    required Invoice invoice,
    required ShopProfile shopProfile,
    required PdfGenerator pdfGenerator,
  }) async
  {
    try{
      final model = InvoiceModel.fromEntity(invoice);
      final downloadUrl = await remoteDataSource.uploadInvoicePdf(
        invoice: model,
        shopProfile: ShopProfileModel.fromEntity(shopProfile),
        pdfGenerator: pdfGenerator,
      );
      return Right(downloadUrl);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
