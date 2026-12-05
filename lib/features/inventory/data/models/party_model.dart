import '../../domain/entities/party.dart';

class PartyModel extends Party {
  const PartyModel({
    required super.id,
    required super.name,
    super.phone,
    required super.type,
    super.address,
    super.balance,
  });

  factory PartyModel.fromJson(Map<String, dynamic> json, [String? docId]) {
    return PartyModel(
      id: docId ?? json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      type: json['type'] as String? ?? 'SUPPLIER',
      address: json['address'] as String?,
      balance: json['balance'] as double?,
    );
  }

  factory PartyModel.fromEntity(Party entity) {
    return PartyModel(
      id: entity.id,
      name: entity.name,
      phone: entity.phone,
      type: entity.type,
      address: entity.address,
      balance: entity.balance,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'type': type,
      'address': address,
      'balance': balance,
    };
  }
}
