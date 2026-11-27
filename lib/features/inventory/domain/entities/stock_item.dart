import 'package:equatable/equatable.dart';

class StockItem extends Equatable {
  final String id;
  final String name;
  final double costPrice;
  final double sellingPrice;
  final int quantity;
  final double taxPercentage;
  final DateTime updatedAt;

  const StockItem({
    required this.id,
    required this.name,
    required this.costPrice,
    required this.sellingPrice,
    required this.quantity,
    this.taxPercentage = 10.0,
    required this.updatedAt,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        costPrice,
        sellingPrice,
        quantity,
        taxPercentage,
        updatedAt,
      ];
}
