import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/invoice.dart';
import '../../domain/entities/invoice_item.dart';

class InvoiceItemModel extends InvoiceItem {
  const InvoiceItemModel({
    required super.itemId,
    required super.itemName,
    required super.quantity,
    required super.unitPrice,
    super.taxPercentage = 10.0,
    super.warrantyPeriod = 'None',
  });

  factory InvoiceItemModel.fromJson(Map<String, dynamic> json) {
    return InvoiceItemModel(
      itemId: json['itemId'] as String? ?? '',
      itemName: json['itemName'] as String? ?? '',
      quantity: (json['quantity'] as num?)?.toInt() ?? 0,
      unitPrice: (json['unitPrice'] as num?)?.toDouble() ?? 0.0,
      taxPercentage: (json['taxPercentage'] as num?)?.toDouble() ?? 10.0,
      warrantyPeriod: json['warrantyPeriod'] as String? ?? 'None',
    );
  }

  factory InvoiceItemModel.fromEntity(InvoiceItem entity) {
    return InvoiceItemModel(
      itemId: entity.itemId,
      itemName: entity.itemName,
      quantity: entity.quantity,
      unitPrice: entity.unitPrice,
      taxPercentage: entity.taxPercentage,
      warrantyPeriod: entity.warrantyPeriod,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'itemId': itemId,
      'itemName': itemName,
      'quantity': quantity,
      'unitPrice': unitPrice,
      'taxPercentage': taxPercentage,
      'warrantyPeriod': warrantyPeriod,
    };
  }
}

class InvoiceModel extends Invoice {
  const InvoiceModel({
    required super.id,
    required super.invoiceNumber,
    super.customerName,
    required super.customerPhone,
    super.partyTaxId,
    super.isTaxInvoice = false,
    required super.items,
    required super.totalAmount,
    required super.createdAt,
  });

  factory InvoiceModel.fromJson(Map<String, dynamic> json, [String? docId]) {
    DateTime parsedCreatedAt;
    if (json['createdAt'] is Timestamp) {
      parsedCreatedAt = (json['createdAt'] as Timestamp).toDate();
    } else if (json['createdAt'] is String) {
      parsedCreatedAt = DateTime.parse(json['createdAt'] as String);
    } else {
      parsedCreatedAt = DateTime.now();
    }

    final rawItems = json['items'] as List<dynamic>? ?? [];
    final itemList = rawItems
        .map((item) => InvoiceItemModel.fromJson(item as Map<String, dynamic>))
        .toList();

    return InvoiceModel(
      id: docId ?? json['id'] as String? ?? '',
      invoiceNumber: json['invoiceNumber'] as String? ?? '',
      customerName: json['customerName'] as String?,
      customerPhone: json['customerPhone'] as String? ?? '',
      partyTaxId: json['partyTaxId'] as String?,
      isTaxInvoice: json['isTaxInvoice'] as bool? ?? false,
      items: itemList,
      totalAmount: (json['totalAmount'] as num?)?.toDouble() ?? 0.0,
      createdAt: parsedCreatedAt,
    );
  }

  factory InvoiceModel.fromEntity(Invoice entity) {
    return InvoiceModel(
      id: entity.id,
      invoiceNumber: entity.invoiceNumber,
      customerName: entity.customerName,
      customerPhone: entity.customerPhone,
      partyTaxId: entity.partyTaxId,
      isTaxInvoice: entity.isTaxInvoice,
      items: entity.items,
      totalAmount: entity.totalAmount,
      createdAt: entity.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'invoiceNumber': invoiceNumber,
      'customerName': customerName,
      'customerPhone': customerPhone,
      'partyTaxId': partyTaxId,
      'isTaxInvoice': isTaxInvoice,
      'items': items.map((item) => InvoiceItemModel.fromEntity(item).toJson()).toList(),
      'totalAmount': totalAmount,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
