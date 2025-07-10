class Owner { 
  final String ownerId;
  final String address;
  final String phone;
  final String userId; // Relación con usuarios

  Owner({
    required this.ownerId,
    required this.address,
    required this.phone,
    required this.userId,
  });

  // Constructor factory para crear un Owner desde JSON
  factory Owner.fromJson(Map<String, dynamic> json) {
    return Owner(
      ownerId: json['ownerId'] as String? ?? '',
      address: json['address'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      userId: _extractId(json['userId']),
    );
  }
  
  // Helper method to extract ID from potentially expanded relations
  static String _extractId(dynamic value) {
    if (value is Map<String, dynamic>) {
      return value['\$id'] as String? ?? '';
    }
    return value as String? ?? '';
  }

  // Método para convertir un Owner a JSON
  Map<String, dynamic> toJson() {
    return {
      'ownerId': ownerId,
      'address': address,
      'phone': phone,
      'userId': userId,
    };
  }

  // Método copyWith para crear una nueva instancia con valores actualizados
  Owner copyWith({
    String? ownerId,
    String? address,
    String? phone,
    String? userId,
  }) {
    return Owner(
      ownerId: ownerId ?? this.ownerId,
      address: address ?? this.address,
      phone: phone ?? this.phone,
      userId: userId ?? this.userId,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Owner &&
        other.ownerId == ownerId &&
        other.address == address &&
        other.phone == phone &&
        other.userId == userId;
  }

  @override
  int get hashCode {
    return ownerId.hashCode ^
        address.hashCode ^
        phone.hashCode ^
        userId.hashCode;
  }

  @override
  String toString() {
    return 'Owner(ownerId: $ownerId, address: $address, phone: $phone, userId: $userId)';
  }
}