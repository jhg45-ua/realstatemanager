enum UserType { owner, company, operator }

class User {
  final String userId;
  final String name;
  final String email;
  final String password;
  final UserType userType;
  final DateTime creationDate;
  final DateTime updateDate;

  User({
    required this.userId,
    required this.name,
    required this.email,
    required this.password,
    required this.userType,
    required this.creationDate,
    required this.updateDate,
  });
}