import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:simple_stock/features/invoicing/domain/usecases/upload_invoice.dart';
import '../../../../core/utils/pdf_generator.dart';
import '../../../auth_license/domain/entities/shop_profile.dart';
import '../../../../core/utils/whatsapp_launcher.dart';
import '../../../auth_license/domain/usecases/get_current_user_id.dart';
import '../../domain/entities/invoice.dart';
import '../../domain/usecases/create_invoice.dart';
import '../../domain/usecases/get_invoices.dart';
import 'invoice_state.dart';

class InvoiceCubit extends Cubit<InvoiceState> {
  final CreateInvoice createInvoice;
  final GetInvoices getInvoices;
  final UploadInvoice uploadInvoice;
  final PdfGenerator pdfGenerator;
  final GetCurrentUserId tenantId;

  InvoiceCubit({
    required this.createInvoice,
    required this.getInvoices,
    required this.uploadInvoice,
    required this.pdfGenerator,
    required this.tenantId,
  }) : super(InvoiceInitial());

  Future<void> submitAndShareInvoice({
    required Invoice invoice,
    required ShopProfile shopProfile,
    bool launchWhatsApp = false,
  }) async
  {
    emit(InvoiceLoading());
    String invoiceUrl = '';
    final result = await createInvoice(
      CreateInvoiceParams(tenantId: tenantId(), invoice: invoice),
    );

    result.fold(
      (failure) => emit(InvoiceError(failure.message)),
      (savedInvoice) async {
        try {
          final uploadResult = await uploadInvoice(
            UploadInvoiceParams(
              invoice: savedInvoice,
              shopProfile: shopProfile,
              pdfGenerator: pdfGenerator,
            ),
            );
          uploadResult.fold(
            (failure) => emit(InvoiceError(failure.message)),
            (downloadUrl) {
              invoiceUrl = downloadUrl;
            }
          );
          if (launchWhatsApp && savedInvoice.customerPhone.isNotEmpty) {
            await WhatsAppLauncher.shareInvoiceViaWhatsApp(
              invoice: savedInvoice,
              shopName: shopProfile.shopName,
              defaultCountryCode:
                shopProfile.phoneNumber,
            );
          }
          emit(InvoiceCreatedSuccess(savedInvoice));
        } catch (e) {
          // If WhatsApp fails to launch, still treat invoice creation as successful but state warning
          emit(InvoiceCreatedSuccess(savedInvoice));
        }
      },
    );
  }

  Future<void> loadInvoices() async {
    emit(InvoiceLoading());
    final result = await getInvoices(
      GetInvoicesParams(tenantId: tenantId()),
    );

    result.fold(
      (failure) => emit(InvoiceError(failure.message)),
      (invoices) => emit(InvoicesLoaded(invoices)),
    );
  }

}
