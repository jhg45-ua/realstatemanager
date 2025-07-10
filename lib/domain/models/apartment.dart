enum RentType {
  longStay,
  shortStay,
  temporal,
  vacation,
  other,
}

class Apartment {
  final String apartmentId;
  final String nickname;
  final String address;
  final RentType rentType;
  final String ownerId; // Relación con propietarios

  Apartment({
    required this.apartmentId,
    required this.nickname,
    required this.address,
    required this.rentType,
    required this.ownerId,
  });

  // Constructor factory para crear un Apartment desde JSON
  factory Apartment.fromJson(Map<String, dynamic> json) {
    return Apartment(
      apartmentId: json['apartmentId'] as String? ?? '',
      nickname: json['nickname'] as String? ?? '',
      address: json['address'] as String? ?? '',
      rentType: _rentTypeFromString(json['rentType'] as String? ?? 'other'),
      ownerId: json['ownerId'] as String? ?? '',
    );
  }

  // Método para convertir un Apartment a JSON

  Map<String, dynamic> toJson() {
    return {
      'apartmentId': apartmentId,
      'nickname': nickname,
      'address': address,
      'rentType': _rentTypeToString(rentType),
      'ownerId': ownerId,
    };
  }

  static RentType _rentTypeFromString(String value) {
    switch (value) {
      case 'longStay':
        return RentType.longStay;
      case 'shortStay':
        return RentType.shortStay;
      case 'temporal':
        return RentType.temporal;
      case 'vacation':
        return RentType.vacation;
      case 'other':
        return RentType.other;
      default:
        return RentType.other;
    }
  }

  static String _rentTypeToString(RentType type) {
    switch (type) {
      case RentType.longStay:
        return 'longStay';
      case RentType.shortStay:
        return 'shortStay';
      case RentType.temporal:
        return 'temporal';
      case RentType.vacation:
        return 'vacation';
      case RentType.other:
        return 'other';
    }
  }

  // Método copyWith para crear una nueva instancia con valores actualizados
  Apartment copyWith({
    String? apartmentId,
    String? nickname,
    String? address,
    RentType? rentType,
    String? ownerId,
  }) {
    return Apartment(
      apartmentId: apartmentId ?? this.apartmentId,
      nickname: nickname ?? this.nickname,
      address: address ?? this.address,
      rentType: rentType ?? this.rentType,
      ownerId: ownerId ?? this.ownerId,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Apartment &&
        other.apartmentId == apartmentId &&
        other.nickname == nickname &&
        other.address == address &&
        other.rentType == rentType &&
        other.ownerId == ownerId;
  }

  @override
  int get hashCode {
    return apartmentId.hashCode ^
        nickname.hashCode ^
        address.hashCode ^
        rentType.hashCode ^
        ownerId.hashCode;
  }

  @override
  String toString() {
    return 'Apartment(apartmentId: $apartmentId, nickname: $nickname, address: $address, rentType: $rentType, ownerId: $ownerId)';
  }
}
