import 'package:realstatemanager/domain/models/apartment.dart';
import 'package:realstatemanager/domain/repositories/db_repository.dart';

// Use case for getting an apartment by its ID
// This use case is responsible for getting an apartment from the database
// It takes the apartment ID as input and returns the apartment
class GetApartmentByIdUseCase {
  final DbRepository _repository;
  GetApartmentByIdUseCase(this._repository);

  // Gets an apartment by its ID
  // Returns the apartment
  Future<Apartment> call(String apartmentId) async {
    return await _repository.getApartmentById(apartmentId);
  }
}
