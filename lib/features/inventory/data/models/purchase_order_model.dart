import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/purchase_order.dart';

class PurchaseOrderModel extends PurchaseOrder {
  const PurchaseOrderModel({
    required super.id,
    required super.partyId,
    required super.partyName,
    required super.itemId,
    required super.itemName,
    required super.quantity,
    required super.unitCostPrice,
    required super.totalAmount,
    required super.purchaseDate,
  });

  factory PurchaseOrderModel.fromJson(Map<String, dynamic> json, [String? docId]) {
    DateTime parsedDate;
    if (json['purchaseDate'] is Timestamp) {
      parsedDate = (json['purchaseDate'] as Timestamp).toDate();
    } else if (json['purchaseDate'] is String) {
      parsedDate = DateTime.parse(json['purchaseDate'] as String);
    } else {
      parsedDate = DateTime.now();
    }

    return PurchaseOrderModel(
      id: docId ?? json['id'] as String? ?? '',
      partyId: json['partyId'] as String? ?? '',
      partyName: json['partyName'] as String? ?? '',
      itemId: json['itemId'] as String? ?? '',
      itemName: json['itemName'] as String? ?? '',
      quantity: (json['quantity'] as num?)?.toInt() ?? 0,
      unitCostPrice: (json['unitCostPrice'] as num?)?.toDouble() ?? 0.0,
      totalAmount: (json['totalAmount'] as num?)?.toDouble() ?? 0.0,
      purchaseDate: parsedDate,
    );
  }

  factory PurchaseOrderModel.fromEntity(PurchaseOrder entity) {
    return PurchaseOrderModel(
      id: entity.id,
      partyId: entity.partyId,
      partyName: entity.partyName,
      itemId: entity.itemId,
      itemName: entity.itemName,
      quantity: entity.quantity,
      unitCostPrice: entity.unitCostPrice,
      totalAmount: entity.totalAmount,
      purchaseDate: entity.purchaseDate,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'partyId': partyId,
      'partyName': partyName,
      'itemId': itemId,
      'itemName': itemName,
      'quantity': quantity,
      'unitCostPrice': unitCostPrice,
      'totalAmount': totalAmount,
      'purchaseDate': Timestamp.fromDate(purchaseDate),
    };
  }
}
