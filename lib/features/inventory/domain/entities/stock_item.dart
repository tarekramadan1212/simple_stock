import 'package:equatable/equatable.dart';

class StockItem extends Equatable {
  final String id;
  final String name;
  final String category;
  final String brand;
  final double costPrice;
  final double sellingPrice;
  final int quantity;
  final double taxPercentage;
  final DateTime updatedAt;

  const StockItem({
    required this.id,
    required this.name,
    required this.category,
    required this.brand,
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
        category,
        brand,
        costPrice,
        sellingPrice,
        quantity,
        taxPercentage,
        updatedAt,
      ];
}
