class Operator {
  final String userId;
  final String companyId; // Volver a hacer requerido
  final String? phone;


  Operator({
    required this.userId,
    required this.companyId, // Volver a ser requerido
    this.phone,
  });

}