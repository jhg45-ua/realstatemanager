// Owner domain model representing a property owner
// Contains information about the owner and links to its user account
class Owner { 
  final String ownerId;
  final String address;
  final String phone;
  final String userId; // Reference to the user account

  Owner({
    required this.ownerId,
    required this.address,
    required this.phone,
    required this.userId,
  });

  // Factory constructor to create an Owner from JSON data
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

  // Converts the Owner instance to a JSON Map
  Map<String, dynamic> toJson() {
    return {
      'ownerId': ownerId,
      'address': address,
      'phone': phone,
      'userId': userId,
    };
  }

  // Creates a new instance with updated values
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

  // Equality operator for Owner comparison
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Owner &&
        other.ownerId == ownerId &&
        other.address == address &&
        other.phone == phone &&
        other.userId == userId;
  }

  // Hash code implementation for proper object comparison
  @override
  int get hashCode {
    return ownerId.hashCode ^
        address.hashCode ^
        phone.hashCode ^
        userId.hashCode;
  }

  // Returns a string representation of the Owner
  @override
  String toString() {
    return 'Owner(ownerId: $ownerId, address: $address, phone: $phone, userId: $userId)';
  }
}