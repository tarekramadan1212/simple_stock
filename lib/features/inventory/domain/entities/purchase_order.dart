import 'package:equatable/equatable.dart';

class PurchaseOrder extends Equatable {
  final String id;
  final String partyId;
  final String partyName;
  final String itemId;
  final String itemName;
  final int quantity;
  final double unitCostPrice;
  final double totalAmount;
  final DateTime purchaseDate;

  const PurchaseOrder({
    required this.id,
    required this.partyId,
    required this.partyName,
    required this.itemId,
    required this.itemName,
    required this.quantity,
    required this.unitCostPrice,
    required this.totalAmount,
    required this.purchaseDate,
  });

  @override
  List<Object?> get props => [
        id,
        partyId,
        partyName,
        itemId,
        itemName,
        quantity,
        unitCostPrice,
        totalAmount,
        purchaseDate,
      ];
}
