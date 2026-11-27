import 'package:equatable/equatable.dart';

class InvoiceItem extends Equatable {
  final String itemId;
  final String itemName;
  final int quantity;
  final double unitPrice;
  final double taxPercentage;
  final String warrantyPeriod;

  const InvoiceItem({
    required this.itemId,
    required this.itemName,
    required this.quantity,
    required this.unitPrice,
    this.taxPercentage = 10.0,
    this.warrantyPeriod = 'None',
  });

  double get itemSubtotal => quantity * unitPrice;
  double get itemTax => itemSubtotal * (taxPercentage / 100);
  double get itemTotal => itemSubtotal + itemTax;

  @override
  List<Object?> get props => [
        itemId,
        itemName,
        quantity,
        unitPrice,
        taxPercentage,
        warrantyPeriod,
      ];
}
