enum RentType { rental, sale, both }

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
      apartmentId: json['apartmentId'] as String,
      nickname: json['nickname'] as String,
      address: json['address'] as String,
      rentType: RentType.values.firstWhere(
        (e) => e.toString().split('.').last == json['rentType'],
      ),
      ownerId: json['ownerId'] as String,
    );
  }

  // Método para convertir un Apartment a JSON
  Map<String, dynamic> toJson() {
    return {
      'apartmentId': apartmentId,
      'nickname': nickname,
      'address': address,
      'rentType': rentType.toString().split('.').last,
      'ownerId': ownerId,
    };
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
