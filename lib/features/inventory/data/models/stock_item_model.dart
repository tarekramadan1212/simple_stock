import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/stock_item.dart';

class StockItemModel extends StockItem {
  const StockItemModel({
    required super.id,
    required super.name,
    required super.category,
    required super.brand,
    required super.costPrice,
    required super.sellingPrice,
    required super.quantity,
    super.taxPercentage = 10.0,
    required super.updatedAt,
  });

  factory StockItemModel.fromJson(Map<String, dynamic> json, [String? docId]) {
    DateTime parsedUpdatedAt;
    if (json['updatedAt'] is Timestamp) {
      parsedUpdatedAt = (json['updatedAt'] as Timestamp).toDate();
    } else if (json['updatedAt'] is String) {
      parsedUpdatedAt = DateTime.parse(json['updatedAt'] as String);
    } else {
      parsedUpdatedAt = DateTime.now();
    }

    return StockItemModel(
      id: docId ?? json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      category: json['category'] as String? ?? 'None',
      brand: json['brand'] as String? ?? 'None',
      costPrice: (json['costPrice'] as num?)?.toDouble() ?? 0.0,
      sellingPrice: (json['sellingPrice'] as num?)?.toDouble() ?? 0.0,
      quantity: (json['quantity'] as num?)?.toInt() ?? 0,
      taxPercentage: (json['taxPercentage'] as num?)?.toDouble() ?? 10.0,
      updatedAt: parsedUpdatedAt,
    );
  }

  factory StockItemModel.fromEntity(StockItem entity) {
    return StockItemModel(
      id: entity.id,
      name: entity.name,
      category: entity.category,
      brand: entity.brand,
      costPrice: entity.costPrice,
      sellingPrice: entity.sellingPrice,
      quantity: entity.quantity,
      taxPercentage: entity.taxPercentage,
      updatedAt: entity.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'brand': brand,
      'costPrice': costPrice,
      'sellingPrice': sellingPrice,
      'quantity': quantity,
      'taxPercentage': taxPercentage,
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }
}
