class Operator {
  final String userId;
  final String companyId;
  final String? phone;


  Operator({
    required this.userId,
    required this.companyId,
    this.phone,
  });

  factory Operator.fromMap(Map<String, dynamic> map) {
    return Operator(
      userId: map['userId'] is String ? map['userId'] : map['userId']['\$id'],
      companyId: map['companyId'] is String ? map['companyId'] : map['companyId']['\$id'],
      phone: map['phone'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'companyId': companyId,
      'phone': phone,
    };
  }
}