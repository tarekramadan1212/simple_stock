import 'package:equatable/equatable.dart';

class PurchaseOrder extends Equatable {
  final String id;
  final String partyId;
  final String partyName;
  final String? phone;
  final String itemId;
  final String itemName;
  final String category;
  final String brand;
  final int quantity;
  final double unitCostPrice;
  final double totalAmount;
  final DateTime purchaseDate;
  final double? sellingPrice;
  final double? taxPercentage;

  const PurchaseOrder({
    required this.id,
    required this.partyId,
    required this.partyName,
    required this.itemId,
    required this.itemName,
    required this.category,
    required this.brand,
    required this.quantity,
    required this.unitCostPrice,
    required this.totalAmount,
    required this.purchaseDate,
    this.sellingPrice,
    this.taxPercentage,
    this.phone,
  });

  @override
  List<Object?> get props => [
        id,
        partyId,
        partyName,
        itemId,
        itemName,
        category,
        brand,
        quantity,
        unitCostPrice,
        totalAmount,
        purchaseDate,
        sellingPrice,
        taxPercentage,
        phone,
      ];
}
