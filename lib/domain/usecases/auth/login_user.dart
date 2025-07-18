import 'package:realstatemanager/domain/repositories/auth_repository.dart';

// Use case for logging in a user
// This use case is responsible for logging in a user with email and password
// It takes the email and password as input and returns the user ID
class LoginUser {
  final AuthRepository repository;

  LoginUser(this.repository);

  // Logs in a user with email and password
  // Returns the user ID
  Future<String> call({required String email, required String password,}) {
    return repository.login(
      email: email, 
      password: password
    );
  }
}