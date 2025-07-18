import 'package:realstatemanager/domain/repositories/auth_repository.dart';

// Use case for logging out a user
// This use case is responsible for logging out a user
// It takes the user ID as input and returns the user data
class LogoutUser {
  final AuthRepository repository;

  LogoutUser(this.repository);

  // Logs out a user
  // Returns the user data
  Future<void>call() {
    return repository.logout();
  }
}
