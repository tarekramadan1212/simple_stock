import 'package:equatable/equatable.dart';
import 'invoice_item.dart';

class Invoice extends Equatable {
  final String id;
  final String invoiceNumber;
  final String? customerName;
  final String customerPhone;
  final String? partyTaxId;
  final bool isTaxInvoice;
  final List<InvoiceItem> items;
  final double totalAmount;
  final DateTime createdAt;

  const Invoice({
    required this.id,
    required this.invoiceNumber,
    this.customerName,
    required this.customerPhone,
    this.partyTaxId,
    this.isTaxInvoice = false,
    required this.items,
    required this.totalAmount,
    required this.createdAt,
  });

  double get subtotal => items.fold(0.0, (sum, item) => sum + item.itemSubtotal);
  double get totalTax => items.fold(0.0, (sum, item) => sum + item.itemTax);

  @override
  List<Object?> get props => [
        id,
        invoiceNumber,
        customerName,
        customerPhone,
        partyTaxId,
        isTaxInvoice,
        items,
        totalAmount,
        createdAt,
      ];
}
