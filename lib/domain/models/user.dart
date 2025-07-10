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

  // Constructor factory para crear un User desde JSON
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      userId: json['userId'] as String? ?? '',
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      password: json['password'] as String? ?? '',
      userType: _userTypeFromString(json['userType'] as String? ?? 'owner'),
      creationDate: _parseDate(json['creationDate']),
      updateDate: _parseDate(json['updateDate']),
    );
  }
  
  // Helper method to parse dates safely
  static DateTime _parseDate(dynamic dateValue) {
    if (dateValue == null) return DateTime.now();
    if (dateValue is DateTime) return dateValue;
    try {
      return DateTime.parse(dateValue.toString());
    } catch (e) {
      return DateTime.now();
    }
  }
  
  // Helper method to convert string to UserType safely
  static UserType _userTypeFromString(String value) {
    switch (value.toLowerCase()) {
      case 'owner':
        return UserType.owner;
      case 'company':
        return UserType.company;
      case 'operator':
        return UserType.operator;
      default:
        return UserType.owner;
    }
  }

  // Método para convertir un User a JSON
  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'name': name,
      'email': email,
      'password': password,
      'userType': userType.toString().split('.').last,
      'creationDate': creationDate.toIso8601String(),
      'updateDate': updateDate.toIso8601String(),
    };
  }

  // Método copyWith para crear una nueva instancia con valores actualizados
  User copyWith({
    String? userId,
    String? name,
    String? email,
    String? password,
    UserType? userType,
    DateTime? creationDate,
    DateTime? updateDate,
  }) {
    return User(
      userId: userId ?? this.userId,
      name: name ?? this.name,
      email: email ?? this.email,
      password: password ?? this.password,
      userType: userType ?? this.userType,
      creationDate: creationDate ?? this.creationDate,
      updateDate: updateDate ?? this.updateDate,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is User &&
        other.userId == userId &&
        other.name == name &&
        other.email == email &&
        other.password == password &&
        other.userType == userType &&
        other.creationDate == creationDate &&
        other.updateDate == updateDate;
  }

  @override
  int get hashCode {
    return userId.hashCode ^
        name.hashCode ^
        email.hashCode ^
        password.hashCode ^
        userType.hashCode ^
        creationDate.hashCode ^
        updateDate.hashCode;
  }

  @override
  String toString() {
    return 'User(userId: $userId, name: $name, email: $email, userType: $userType, creationDate: $creationDate, updateDate: $updateDate)';
  }
}