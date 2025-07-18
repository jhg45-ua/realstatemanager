import 'package:realstatemanager/domain/repositories/db_repository.dart';

// Use case for updating an owner
// This use case is responsible for updating an owner in the database
// It takes the user ID and owner data as input and returns the updated owner data
class UpdateOwner {
  final DbRepository repository;

  UpdateOwner(this.repository);

  // Updates an owner in the database
  // Returns the updated owner data
  Future<void> call(String userId, Map<String, dynamic> ownerData) async {
    return await repository.updateOwner(userId, ownerData);
  }
}
