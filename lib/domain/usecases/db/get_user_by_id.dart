import 'package:realstatemanager/domain/repositories/db_repository.dart';

// Use case for getting a user by their ID
// This use case is responsible for getting a user from the database
// It takes the user ID as input and returns the user data
class GetUserById {
  final DbRepository repository;

  GetUserById(this.repository);

  // Gets a user by their ID
  // Returns the user data
  Future<Map<String, dynamic>> call(String userId) async {
    return await repository.getUserById(userId);
  }
}