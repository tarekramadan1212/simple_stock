import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/purchase_order.dart';

class PurchaseOrderModel extends PurchaseOrder {
  const PurchaseOrderModel({
    required super.id,
    required super.partyId,
    required super.partyName,
    required super.itemId,
    required super.itemName,
    required super.category,
    required super.brand,
    required super.quantity,
    required super.unitCostPrice,
    required super.totalAmount,
    required super.purchaseDate,
    super.sellingPrice,
    super.taxPercentage,
    super.phone,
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
      category: json['category'] as String? ?? 'None',
      brand: json['brand'] as String? ?? 'None',
      quantity: (json['quantity'] as num?)?.toInt() ?? 0,
      unitCostPrice: (json['unitCostPrice'] as num?)?.toDouble() ?? 0.0,
      totalAmount: (json['totalAmount'] as num?)?.toDouble() ?? 0.0,
      purchaseDate: parsedDate,
      sellingPrice: (json['sellingPrice'] as num?)?.toDouble() ?? 0.0,
      taxPercentage: (json['taxPercentage'] as num?)?.toDouble() ?? 0.0,
      phone: json['phone'] as String?,
    );
  }

  factory PurchaseOrderModel.fromEntity(PurchaseOrder entity) {
    return PurchaseOrderModel(
      id: entity.id,
      partyId: entity.partyId,
      partyName: entity.partyName,
      itemId: entity.itemId,
      itemName: entity.itemName,
      category: entity.category,
      brand: entity.brand,
      quantity: entity.quantity,
      unitCostPrice: entity.unitCostPrice,
      totalAmount: entity.totalAmount,
      purchaseDate: entity.purchaseDate,
      sellingPrice: entity.sellingPrice,
      taxPercentage: entity.taxPercentage,
      phone: entity.phone,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'partyId': partyId,
      'partyName': partyName,
      'itemId': itemId,
      'itemName': itemName,
      'category': category,
      'brand': brand,
      'quantity': quantity,
      'unitCostPrice': unitCostPrice,
      'totalAmount': totalAmount,
      'purchaseDate': Timestamp.fromDate(purchaseDate),
      'sellingPrice': sellingPrice,
      'taxPercentage': taxPercentage,
      'phone': phone,
    };
  }
}
