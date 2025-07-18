import 'package:realstatemanager/domain/repositories/auth_repository.dart';

// Use case for checking if a user is new
// This use case is responsible for checking if a user is new based on their creation date
// It takes the user creation date and a timestamp before authentication as input
// It returns true if the user is new, false otherwise
class IsNewUser {
  final AuthRepository repository;

  IsNewUser(this.repository);

  // Checks if a user is new based on their creation date
  // Returns true if the user is new, false otherwise
  Future<bool> call({required String userCreatedAt, required DateTime beforeAuthTime}) async {
    return await repository.isNewUser(userCreatedAt, beforeAuthTime);
  }
} 