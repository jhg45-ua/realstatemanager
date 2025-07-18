import 'package:realstatemanager/domain/repositories/auth_repository.dart';

// Use case for getting the current user
// This use case is responsible for getting the current user from the database
// It returns the current user
class GetCurrentUser {
  final AuthRepository repository;

  GetCurrentUser(this.repository);

  // Gets the current user from the database
  // Returns the current user
  Future<Map<String, dynamic>> call() {
    return repository.getCurrentUser();
  }
} 