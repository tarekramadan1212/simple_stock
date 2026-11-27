import 'dart:typed_data';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../../features/auth_license/domain/entities/shop_profile.dart';
import '../../features/invoicing/domain/entities/invoice.dart';

class PdfGenerator {
   Future<Uint8List> generateInvoicePdf({
    required Invoice invoice,
    ShopProfile? shopProfile,
  }) async {
    final pdf = pw.Document();

    final currencyFormatter = NumberFormat.currency(symbol: '\$', decimalDigits: 2);
    final dateFormatter = DateFormat('yyyy-MM-dd HH:mm');

    final shopName = shopProfile?.shopName ?? 'Simple Stock Shop';
    final shopPhone = shopProfile?.phoneNumber ?? '';
    final shopAddress = shopProfile?.address ?? '';
    final shopTaxId = shopProfile?.taxNumber ?? '';

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Header Row (Shop Details & Title)
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        shopName,
                        style: pw.TextStyle(
                          fontSize: 20,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      if (shopAddress.isNotEmpty)
                        pw.Text(shopAddress, style: const pw.TextStyle(fontSize: 10)),
                      if (shopPhone.isNotEmpty)
                        pw.Text('Phone: $shopPhone', style: const pw.TextStyle(fontSize: 10)),
                      if (shopTaxId.isNotEmpty)
                        pw.Text('Tax ID: $shopTaxId', style: const pw.TextStyle(fontSize: 10)),
                    ],
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text(
                        invoice.isTaxInvoice ? 'TAX INVOICE' : 'INVOICE',
                        style: pw.TextStyle(
                          fontSize: 22,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.green900,
                        ),
                      ),
                      pw.SizedBox(height: 4),
                      pw.Text(
                        'Invoice #: ${invoice.invoiceNumber}',
                        style: pw.TextStyle(
                          fontSize: 12,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      pw.Text(
                        'Date: ${dateFormatter.format(invoice.createdAt)}',
                        style: const pw.TextStyle(fontSize: 10),
                      ),
                    ],
                  ),
                ],
              ),

              pw.SizedBox(height: 20),
              pw.Divider(),
              pw.SizedBox(height: 10),

              // Customer Details Section
              pw.Container(
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(
                  color: PdfColors.grey100,
                  borderRadius: const pw.BorderRadius.all(pw.Radius.circular(6)),
                ),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          'Customer Info',
                          style: pw.TextStyle(
                            fontSize: 11,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                        if (invoice.customerName != null && invoice.customerName!.isNotEmpty)
                          pw.Text('Name: ${invoice.customerName}', style: const pw.TextStyle(fontSize: 10)),
                        pw.Text('Phone: ${invoice.customerPhone}', style: const pw.TextStyle(fontSize: 10)),
                      ],
                    ),
                    if (invoice.partyTaxId != null && invoice.partyTaxId!.isNotEmpty)
                      pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.end,
                        children: [
                          pw.Text(
                            'Tax Details',
                            style: pw.TextStyle(
                              fontSize: 11,
                              fontWeight: pw.FontWeight.bold,
                            ),
                          ),
                          pw.Text('Customer Tax ID: ${invoice.partyTaxId}', style: const pw.TextStyle(fontSize: 10)),
                        ],
                      ),
                  ],
                ),
              ),

              pw.SizedBox(height: 20),

              // Items Table
              pw.TableHelper.fromTextArray(
                headers: ['#', 'Item Name', 'Warranty', 'Qty', 'Unit Price', 'Tax %', 'Total'],
                headerStyle: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.white,
                ),
                headerDecoration: const pw.BoxDecoration(
                  color: PdfColors.green800,
                ),
                cellHeight: 25,
                cellAlignments: {
                  0: pw.Alignment.centerLeft,
                  1: pw.Alignment.centerLeft,
                  2: pw.Alignment.center,
                  3: pw.Alignment.centerRight,
                  4: pw.Alignment.centerRight,
                  5: pw.Alignment.centerRight,
                  6: pw.Alignment.centerRight,
                },
                data: List.generate(invoice.items.length, (index) {
                  final item = invoice.items[index];
                  return [
                    '${index + 1}',
                    item.itemName,
                    item.warrantyPeriod,
                    '${item.quantity}',
                    currencyFormatter.format(item.unitPrice),
                    '${item.taxPercentage.toStringAsFixed(1)}%',
                    currencyFormatter.format(item.itemTotal),
                  ];
                }),
              ),

              pw.SizedBox(height: 20),

              // Summary Breakdown
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.end,
                children: [
                  pw.Container(
                    width: 220,
                    child: pw.Column(
                      children: [
                        pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          children: [
                            pw.Text('Subtotal:'),
                            pw.Text(currencyFormatter.format(invoice.subtotal)),
                          ],
                        ),
                        pw.SizedBox(height: 4),
                        pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          children: [
                            pw.Text('Total Tax:'),
                            pw.Text(currencyFormatter.format(invoice.totalTax)),
                          ],
                        ),
                        pw.Divider(),
                        pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          children: [
                            pw.Text(
                              'Grand Total:',
                              style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                            ),
                            pw.Text(
                              currencyFormatter.format(invoice.totalAmount),
                              style: pw.TextStyle(
                                fontWeight: pw.FontWeight.bold,
                                color: PdfColors.green900,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              pw.Spacer(),

              // Footer
              pw.Center(
                child: pw.Text(
                  'Thank you for your business!',
                  style: pw.TextStyle(
                    fontStyle: pw.FontStyle.italic,
                    color: PdfColors.grey700,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );

    return pdf.save();
  }

   Future<void> printOrSharePdf({
    required Invoice invoice,
    ShopProfile? shopProfile,
  }) async {
    final pdfBytes = await generateInvoicePdf(
      invoice: invoice,
      shopProfile: shopProfile,
    );
    await Printing.sharePdf(
      bytes: pdfBytes,
      filename: 'Invoice_${invoice.invoiceNumber}.pdf',
    );
  }
}
