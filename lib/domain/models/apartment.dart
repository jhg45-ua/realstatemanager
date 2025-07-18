// Enumeration of rent types available for apartments
enum RentType {
  longStay,    // Long-term rental
  shortStay,   // Short-term rental
  temporal,    // Temporary rental
  vacation,    // Vacation rental
  other,       // Other types
}

// Apartment domain model representing a rental property
// Contains information about the apartment and links to its owner
class Apartment {
  final String apartmentId;
  final String nickname;      // Display name for the apartment
  final String address;       // Physical address
  final RentType rentType;    // Type of rental (longStay, shortStay, temporal, vacation, other)
  final String ownerId;       // Reference to the owner

  Apartment({
    required this.apartmentId,
    required this.nickname,
    required this.address,
    required this.rentType,
    required this.ownerId,
  });

  // Factory constructor to create an Apartment from JSON data
  // Handles null safety and provides default values
  factory Apartment.fromJson(Map<String, dynamic> json) {
    return Apartment(
      apartmentId: json['apartmentId'] as String? ?? '',
      nickname: json['nickname'] as String? ?? '',
      address: json['address'] as String? ?? '',
      rentType: _rentTypeFromString(json['rentType'] as String? ?? 'other'),
      ownerId: json['ownerId'] as String? ?? '',
    );
  }

  // Converts the Apartment instance to a JSON Map
  Map<String, dynamic> toJson() {
    return {
      'apartmentId': apartmentId,
      'nickname': nickname,
      'address': address,
      'rentType': _rentTypeToString(rentType),
      'ownerId': ownerId,
    };
  }

  // Helper method to safely convert string to RentType enum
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

  // Helper method to convert RentType enum to string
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

  // Creates a new Apartment instance with updated values
  // Uses the copyWith pattern for immutable updates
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

  // Equality operator for Apartment comparison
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

  // Hash code implementation for proper object comparison
  @override
  int get hashCode {
    return apartmentId.hashCode ^
        nickname.hashCode ^
        address.hashCode ^
        rentType.hashCode ^
        ownerId.hashCode;
  }

  // Returns a string representation of the Apartment
  @override
  String toString() {
    return 'Apartment(apartmentId: $apartmentId, nickname: $nickname, address: $address, rentType: $rentType, ownerId: $ownerId)';
  }
}
