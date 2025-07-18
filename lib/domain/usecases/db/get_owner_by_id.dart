import 'package:realstatemanager/domain/repositories/db_repository.dart';

// Use case for getting an owner by its ID
// This use case is responsible for getting an owner from the database
// It takes the owner ID as input and returns the owner data
class GetOwnerById {
  final DbRepository repository;

  GetOwnerById(this.repository);

  // Gets an owner by its ID
  // Returns the owner data
  Future<Map<String, dynamic>> call(String ownerId) async {
    return await repository.getOwnerById(ownerId);
  }
}