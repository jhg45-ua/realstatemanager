import 'package:realstatemanager/domain/repositories/auth_repository.dart';

// Use case for logging in a user with Google
// This use case is responsible for logging in a user with Google
// It takes the user type as input and returns the user data
class LoginWithGoogle {
  final AuthRepository repository;

  LoginWithGoogle(this.repository);

  // Logs in a user with Google
  // Returns the user data
  Future<Map<String, dynamic>> call({required String userType}) {
    return repository.loginWithGoogle(userType: userType);
  }
} 