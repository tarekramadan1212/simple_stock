import 'package:equatable/equatable.dart';

class Party extends Equatable {
  final String id;
  final String name;
  final String phone;
  final String type; // 'SUPPLIER', 'CUSTOMER', or 'BOTH'
  final String? address;

  const Party({
    required this.id,
    required this.name,
    required this.phone,
    required this.type,
    this.address,
  });

  @override
  List<Object?> get props => [id, name, phone, type, address];
}
