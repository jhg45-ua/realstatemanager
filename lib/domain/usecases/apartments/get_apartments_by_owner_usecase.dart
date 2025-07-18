import 'package:realstatemanager/domain/models/apartment.dart';
import 'package:realstatemanager/domain/repositories/db_repository.dart';

// Use case for getting apartments by owner
// This use case is responsible for getting apartments by owner from the database
// It takes the owner ID as input and returns a list of apartments
class GetApartmentsByOwnerUseCase {
  final DbRepository _repository;
  GetApartmentsByOwnerUseCase(this._repository);

  // Gets apartments by owner from the database
  // Returns a list of apartments
  Future<List<Apartment>> call(String ownerId) async {
    return await _repository.getApartmentsByOwner(ownerId);
  }
}
