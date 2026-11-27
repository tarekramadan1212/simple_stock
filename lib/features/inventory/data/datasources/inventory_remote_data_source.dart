import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/party_model.dart';
import '../models/purchase_order_model.dart';
import '../models/stock_item_model.dart';

abstract class InventoryRemoteDataSource {
  Future<List<StockItemModel>> getStockItems(
    String tenantId, {
    String? query,
  });

  Future<StockItemModel> addOrUpdateStockItem(
    String tenantId,
    StockItemModel item,
  );

  Future<List<PartyModel>> getParties(
    String tenantId, {
    String? type,
  });

  Future<PartyModel> addOrUpdateParty(
    String tenantId,
    PartyModel party,
  );

  Future<PurchaseOrderModel> addPurchaseOrder(
    String tenantId,
    PurchaseOrderModel purchaseOrder, {
    double? sellingPrice,
    double? taxPercentage,
  });
}

class InventoryRemoteDataSourceImpl implements InventoryRemoteDataSource {
  final FirebaseFirestore firestore;

  InventoryRemoteDataSourceImpl({required this.firestore});

  CollectionReference _stockRef(String tenantId) {
    return firestore.collection('shops').doc(tenantId).collection('stock_items');
  }

  CollectionReference _partiesRef(String tenantId) {
    return firestore.collection('shops').doc(tenantId).collection('parties');
  }

  CollectionReference _purchasesRef(String tenantId) {
    return firestore.collection('shops').doc(tenantId).collection('purchases');
  }

  @override
  Future<List<StockItemModel>> getStockItems(
    String tenantId, {
    String? query,
  }) async {
    try {
      final snap = await _stockRef(tenantId).get();
      List<StockItemModel> items = snap.docs.map((doc) {
        return StockItemModel.fromJson(
          doc.data() as Map<String, dynamic>,
          doc.id,
        );
      }).toList();

      if (query != null && query.trim().isNotEmpty) {
        final q = query.trim().toLowerCase();
        items = items.where((item) => item.name.toLowerCase().contains(q)).toList();
      }

      items.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      return items;
    } on FirebaseException catch (e) {
      throw ServerException(e.message ?? 'Firestore Error');
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  @override
  Future<StockItemModel> addOrUpdateStockItem(
    String tenantId,
    StockItemModel item,
  ) async {
    try {
      final docRef = item.id.isNotEmpty
          ? _stockRef(tenantId).doc(item.id)
          : _stockRef(tenantId).doc();

      final updatedModel = StockItemModel(
        id: docRef.id,
        name: item.name,
        costPrice: item.costPrice,
        sellingPrice: item.sellingPrice,
        quantity: item.quantity,
        taxPercentage: item.taxPercentage,
        updatedAt: DateTime.now(),
      );

      await docRef.set(updatedModel.toJson(), SetOptions(merge: true));
      return updatedModel;
    } on FirebaseException catch (e) {
      throw ServerException(e.message ?? 'Firestore Error');
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  @override
  Future<List<PartyModel>> getParties(
    String tenantId, {
    String? type,
  }) async {
    try {
      final snap = await _partiesRef(tenantId).get();
      List<PartyModel> parties = snap.docs.map((doc) {
        return PartyModel.fromJson(
          doc.data() as Map<String, dynamic>,
          doc.id,
        );
      }).toList();

      if (type != null && type.isNotEmpty) {
        parties = parties
            .where((p) => p.type.toUpperCase() == type.toUpperCase() || p.type.toUpperCase() == 'BOTH')
            .toList();
      }

      parties.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      return parties;
    } on FirebaseException catch (e) {
      throw ServerException(e.message ?? 'Firestore Error');
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  @override
  Future<PartyModel> addOrUpdateParty(
    String tenantId,
    PartyModel party,
  ) async {
    try {
      final docRef = party.id.isNotEmpty
          ? _partiesRef(tenantId).doc(party.id)
          : _partiesRef(tenantId).doc();

      final updatedParty = PartyModel(
        id: docRef.id,
        name: party.name,
        phone: party.phone,
        type: party.type,
        address: party.address,
      );

      await docRef.set(updatedParty.toJson(), SetOptions(merge: true));
      return updatedParty;
    } on FirebaseException catch (e) {
      throw ServerException(e.message ?? 'Firestore Error');
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  @override
  Future<PurchaseOrderModel> addPurchaseOrder(
    String tenantId,
    PurchaseOrderModel purchaseOrder, {
    double? sellingPrice,
    double? taxPercentage,
  }) async {
    try {
      final purchaseDocRef = purchaseOrder.id.isNotEmpty
          ? _purchasesRef(tenantId).doc(purchaseOrder.id)
          : _purchasesRef(tenantId).doc();

      final stockDocRef = purchaseOrder.itemId.isNotEmpty
          ? _stockRef(tenantId).doc(purchaseOrder.itemId)
          : _stockRef(tenantId).doc();

      final finalPurchase = PurchaseOrderModel(
        id: purchaseDocRef.id,
        partyId: purchaseOrder.partyId,
        partyName: purchaseOrder.partyName,
        itemId: stockDocRef.id,
        itemName: purchaseOrder.itemName,
        quantity: purchaseOrder.quantity,
        unitCostPrice: purchaseOrder.unitCostPrice,
        totalAmount: purchaseOrder.totalAmount,
        purchaseDate: purchaseOrder.purchaseDate,
      );

      // Perform Firestore Transaction to log purchase order & update stock quantity
      await firestore.runTransaction((transaction) async {
        final stockSnap = await transaction.get(stockDocRef);

        int currentQty = 0;
        double currentSellingPrice = sellingPrice ?? purchaseOrder.unitCostPrice;
        double currentTaxPercentage = taxPercentage ?? 10.0;

        if (stockSnap.exists && stockSnap.data() != null) {
          final data = stockSnap.data() as Map<String, dynamic>;
          currentQty = (data['quantity'] as num?)?.toInt() ?? 0;
          if (sellingPrice == null) {
            currentSellingPrice = (data['sellingPrice'] as num?)?.toDouble() ?? purchaseOrder.unitCostPrice;
          }
          if (taxPercentage == null) {
            currentTaxPercentage = (data['taxPercentage'] as num?)?.toDouble() ?? 10.0;
          }
        }

        final newQty = currentQty + purchaseOrder.quantity;

        final updatedStock = StockItemModel(
          id: stockDocRef.id,
          name: purchaseOrder.itemName,
          costPrice: purchaseOrder.unitCostPrice,
          sellingPrice: currentSellingPrice,
          quantity: newQty,
          taxPercentage: currentTaxPercentage,
          updatedAt: DateTime.now(),
        );

        // 1. Save purchase log
        transaction.set(purchaseDocRef, finalPurchase.toJson());
        // 2. Update stock item
        transaction.set(stockDocRef, updatedStock.toJson(), SetOptions(merge: true));
      });

      return finalPurchase;
    } on FirebaseException catch (e) {
      throw ServerException(e.message ?? 'Firestore Error');
    } catch (e) {
      throw ServerException(e.toString());
    }
  }
}
