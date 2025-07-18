// Operator domain model representing a maintenance operator
// Contains information about the operator and links to its user account and maintenance company
class Operator {
  final String operatorId;
  final String phone;
  final String userId; // Reference to the user account
  final String companyId; // Reference to the maintenance company

  Operator({
    required this.operatorId,
    required this.phone,
    required this.userId,
    required this.companyId,
  });

  // Factory constructor to create an Operator from JSON data
  factory Operator.fromJson(Map<String, dynamic> json) {
    return Operator(
      operatorId: json['operatorId'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      userId: _extractId(json['userId']),
      companyId: _extractId(json['companyId']),
    );
  }
  
  // Helper method to extract ID from potentially expanded relations
  static String _extractId(dynamic value) {
    if (value is Map<String, dynamic>) {
      return value['\$id'] as String? ?? '';
    }
    return value as String? ?? '';
  }

  // Converts the Operator instance to a JSON Map
  Map<String, dynamic> toJson() {
    return {
      'operatorId': operatorId,
      'phone': phone,
      'userId': userId,
      'companyId': companyId,
    };
  }

  // Creates a new instance with updated values
  Operator copyWith({
    String? operatorId,
    String? phone,
    String? userId,
    String? companyId,
  }) {
    return Operator(
      operatorId: operatorId ?? this.operatorId,
      phone: phone ?? this.phone,
      userId: userId ?? this.userId,
      companyId: companyId ?? this.companyId,
    );
  }

  // Equality operator for Operator comparison
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Operator &&
        other.operatorId == operatorId &&
        other.phone == phone &&
        other.userId == userId &&
        other.companyId == companyId;
  }

  // Hash code implementation for proper object comparison
  @override
  int get hashCode {
    return operatorId.hashCode ^
        phone.hashCode ^
        userId.hashCode ^
        companyId.hashCode;
  }

  // Returns a string representation of the Operator
  @override
  String toString() {
    return 'Operator(operatorId: $operatorId, phone: $phone, userId: $userId, companyId: $companyId)';
  }
}