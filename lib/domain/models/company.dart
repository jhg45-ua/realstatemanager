class Company {
  final String userId;
  final String companyId;
  final String? companyName;
  final String? address;
  final String? phone;

  Company({
    required this.userId,
    required this.companyId,
    this.companyName,
    this.address,
    this.phone,
  });
}