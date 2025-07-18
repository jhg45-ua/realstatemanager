// MaintenanceCompany domain model representing a maintenance or repair company
// Contains information about the company and links to its user account
class MaintenanceCompany {
  final String companyId;
  final String companyName;
  final String address;
  final String phone;
  final String userId; // Reference to the user account

  MaintenanceCompany({
    required this.companyId,
    required this.companyName,
    required this.address,
    required this.phone,
    required this.userId,
  });

  // Factory constructor to create a MaintenanceCompany from JSON data
  factory MaintenanceCompany.fromJson(Map<String, dynamic> json) {
    return MaintenanceCompany(
      companyId: json['companyId'] as String? ?? '',
      companyName: json['companyName'] as String? ?? '',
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

  // Converts the MaintenanceCompany instance to a JSON Map
  Map<String, dynamic> toJson() {
    return {
      'companyId': companyId,
      'companyName': companyName,
      'address': address,
      'phone': phone,
      'userId': userId,
    };
  }

  // Creates a new instance with updated values
  MaintenanceCompany copyWith({
    String? companyId,
    String? companyName,
    String? address,
    String? phone,
    String? userId,
  }) {
    return MaintenanceCompany(
      companyId: companyId ?? this.companyId,
      companyName: companyName ?? this.companyName,
      address: address ?? this.address,
      phone: phone ?? this.phone,
      userId: userId ?? this.userId,
    );
  }

  // Equality operator for MaintenanceCompany comparison
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is MaintenanceCompany &&
        other.companyId == companyId &&
        other.companyName == companyName &&
        other.address == address &&
        other.phone == phone &&
        other.userId == userId;
  }

  // Hash code implementation for proper object comparison
  @override
  int get hashCode {
    return companyId.hashCode ^
        companyName.hashCode ^
        address.hashCode ^
        phone.hashCode ^
        userId.hashCode;
  }

  // Returns a string representation of the MaintenanceCompany
  @override
  String toString() {
    return 'MaintenanceCompany(companyId: $companyId, companyName: $companyName, address: $address, phone: $phone, userId: $userId)';
  }
}
