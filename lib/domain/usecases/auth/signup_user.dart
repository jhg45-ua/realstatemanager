import 'package:realstatemanager/domain/repositories/auth_repository.dart';

// Use case for signing up a user
// This use case is responsible for signing up a user with email and password
// It takes the email, password, user type and name as input and returns the user data
class SignupUser {
  final AuthRepository repository;

  SignupUser(this.repository);

  // Signs up a user with email and password
  // Returns the user data
  Future<Map<String, String>> call({
    required String email, 
    required String password, 
    required String userType,
    required String name,
  }) {
    return repository.signup(
      email: email, 
      password: password, 
      userType: userType,
      name: name,
    );
  }
}