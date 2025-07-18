import 'package:realstatemanager/domain/repositories/db_repository.dart';

// Use case for updating a user
// This use case is responsible for updating a user in the database
// It takes the user ID and user data as input and returns the updated user data
class UpdateUser {
  final DbRepository repository;

  UpdateUser(this.repository);

  // Updates a user in the database
  // Returns the updated user data
  Future<void> call(String userId, Map<String, dynamic> userData) async {
    // Update the update date
    userData['updateDate'] = DateTime.now().toIso8601String();
    
    return await repository.updateUser(userId, userData);
  }
}
