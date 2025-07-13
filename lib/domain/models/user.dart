/// Enumeration of available user types in the system
enum UserType { owner, company, operator }

/// User domain model representing a user in the system
/// This is the core user entity that can be an owner, company, or operator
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

  /// Factory constructor to create a User from JSON data
  /// Handles null safety and provides default values for missing fields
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
  
  /// Helper method to safely parse date values from various formats
  static DateTime _parseDate(dynamic dateValue) {
    if (dateValue == null) return DateTime.now();
    if (dateValue is DateTime) return dateValue;
    try {
      return DateTime.parse(dateValue.toString());
    } catch (e) {
      return DateTime.now();
    }
  }
  
  /// Helper method to safely convert string to UserType enum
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

  /// Converts the User instance to a JSON Map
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

  /// Creates a new User instance with updated values
  /// Uses the copyWith pattern for immutable updates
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

  /// Equality operator for User comparison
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

  /// Hash code implementation for proper object comparison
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