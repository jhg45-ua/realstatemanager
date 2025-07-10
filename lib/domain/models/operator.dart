class Operator {
  final String operatorId;
  final String phone;
  final String userId; // Relación con usuarios
  final String companyId; // Relación con empresas de mantenimiento

  Operator({
    required this.operatorId,
    required this.phone,
    required this.userId,
    required this.companyId,
  });

  // Constructor factory para crear un Operator desde JSON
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

  // Método para convertir un Operator a JSON
  Map<String, dynamic> toJson() {
    return {
      'operatorId': operatorId,
      'phone': phone,
      'userId': userId,
      'companyId': companyId,
    };
  }

  // Método copyWith para crear una nueva instancia con valores actualizados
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

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Operator &&
        other.operatorId == operatorId &&
        other.phone == phone &&
        other.userId == userId &&
        other.companyId == companyId;
  }

  @override
  int get hashCode {
    return operatorId.hashCode ^
        phone.hashCode ^
        userId.hashCode ^
        companyId.hashCode;
  }

  @override
  String toString() {
    return 'Operator(operatorId: $operatorId, phone: $phone, userId: $userId, companyId: $companyId)';
  }
}