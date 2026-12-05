import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:simple_stock/features/auth_license/data/models/shop_profile_model.dart';
import 'package:simple_stock/features/inventory/data/models/party_model.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/utils/pdf_generator.dart';
import '../models/invoice_model.dart';

abstract class InvoiceRemoteDataSource {
  Future<InvoiceModel> createInvoice(String tenantId, InvoiceModel invoice);

  Future<String> uploadInvoicePdf({
    required InvoiceModel invoice,
    required ShopProfileModel shopProfile,
    required PdfGenerator pdfGenerator,
  });

  Future<List<InvoiceModel>> getInvoices(String tenantId);
}

class InvoiceRemoteDataSourceImpl implements InvoiceRemoteDataSource {
  final FirebaseFirestore firestore;
  final FirebaseStorage storage;

  InvoiceRemoteDataSourceImpl({required this.firestore, required this.storage});

  CollectionReference _invoicesRef(String tenantId) {
    return firestore.collection('shops').doc(tenantId).collection('invoices');
  }

  CollectionReference _stockRef(String tenantId) {
    return firestore
        .collection('shops')
        .doc(tenantId)
        .collection('stock_items');
  }

  CollectionReference _partiesRef(String tenantId) {
    return firestore.collection('shops').doc(tenantId).collection('parties');
  }

  @override
  Future<String> uploadInvoicePdf({
    required InvoiceModel invoice,
    required ShopProfileModel shopProfile,
    required PdfGenerator pdfGenerator,
  }) async
  {
    try {
      final pdfBytes = await pdfGenerator.generateInvoicePdf(
        invoice: invoice,
        shopProfile: shopProfile,
      );
      final String fileName =
          'invoices/${shopProfile.tenantId}/invoice_${invoice.invoiceNumber}_${DateTime.now().millisecondsSinceEpoch}.pdf';
      final Reference storageRef = storage.ref().child(fileName);
      await storageRef.putData(
        pdfBytes,
        SettableMetadata(contentType: 'application/pdf'),
      );

      final String downloadUrl = await storageRef.getDownloadURL();
      return downloadUrl;
    } on FirebaseException catch (error) {
      throw ServerException(error.message ?? 'Firestore Error');
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  @override
  Future<InvoiceModel> createInvoice(
    String tenantId,
    InvoiceModel invoice,
  ) async {
    try {
      final invoiceDocRef = invoice.id.isNotEmpty
          ? _invoicesRef(tenantId).doc(invoice.id)
          : _invoicesRef(tenantId).doc();
      final partyDocRef = _partiesRef(tenantId).doc();

      // Generate invoice number if empty (e.g., INV-1001 base)
      String invoiceNumber = invoice.invoiceNumber;
      if (invoiceNumber.isEmpty) {
        final now = DateTime.now();
        final suffix = now.millisecondsSinceEpoch.toString().substring(7);
        invoiceNumber = 'INV-$suffix';
      }

      final finalInvoiceModel = InvoiceModel(
        id: invoiceDocRef.id,
        invoiceNumber: invoiceNumber,
        customerName: invoice.customerName,
        customerPhone: invoice.customerPhone,
        partyTaxId: invoice.partyTaxId,
        isTaxInvoice: invoice.isTaxInvoice,
        items: invoice.items,
        totalAmount: invoice.totalAmount,
        createdAt: invoice.createdAt,
      );

      if (invoice.customerName != null) {
        final QuerySnapshot querySnapshot = await _partiesRef(tenantId)
            .where('name', isEqualTo: invoice.customerName)
            .limit(1)
            .get();

        if (querySnapshot.docs.isEmpty) {
          final partyModel = PartyModel(
            id: partyDocRef.id,
            name: invoice.customerName!,
            phone: invoice.customerPhone,
            type: 'CUSTOMER',
            balance: invoice.totalAmount,
          );
          await partyDocRef.set(partyModel.toJson());
        }else
          {
            final partyDoc = querySnapshot.docs.first;
            final partyData = partyDoc.data() as Map<String, dynamic>;
            final currentBalance = (partyData['balance'] as num?)?.toDouble() ?? 0.0;
            final newBalance = currentBalance + invoice.totalAmount;
            await partyDocRef.update({'balance': newBalance});
          }
      }

      // Perform transaction to deduct inventory stock and record invoice
      await firestore.runTransaction((transaction) async {
        // 1. Read and verify stock for all items
        final Map<DocumentReference, int> stockUpdates = {};
        for (final item in invoice.items) {
          if (item.itemId.isEmpty) continue;
          final stockDocRef = _stockRef(tenantId).doc(item.itemId);
          final stockSnap = await transaction.get(stockDocRef);

          if (stockSnap.exists && stockSnap.data() != null) {
            final data = stockSnap.data() as Map<String, dynamic>;
            final currentQty = (data['quantity'] as num?)?.toInt() ?? 0;
            final newQty = currentQty - item.quantity;
            stockUpdates[stockDocRef] = newQty < 0 ? 0 : newQty;
          }
        }

        // 2. Save invoice log
        transaction.set(invoiceDocRef, finalInvoiceModel.toJson());

        // 3. Apply stock deductions
        stockUpdates.forEach((docRef, newQty) {
          transaction.update(docRef, {
            'quantity': newQty,
            'updatedAt': Timestamp.fromDate(DateTime.now()),
          });
        });
      });

      return finalInvoiceModel;
    } on FirebaseException catch (e) {
      throw ServerException(e.message ?? 'Firestore Error');
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  @override
  Future<List<InvoiceModel>> getInvoices(String tenantId) async {
    try {
      final snap = await _invoicesRef(tenantId).get();
      final invoices = snap.docs.map((doc) {
        return InvoiceModel.fromJson(
          doc.data() as Map<String, dynamic>,
          doc.id,
        );
      }).toList();

      invoices.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return invoices;
    } on FirebaseException catch (e) {
      throw ServerException(e.message ?? 'Firestore Error');
    } catch (e) {
      throw ServerException(e.toString());
    }
  }
}
