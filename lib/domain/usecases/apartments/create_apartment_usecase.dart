import 'package:realstatemanager/domain/models/apartment.dart';
import 'package:realstatemanager/domain/repositories/db_repository.dart';

// Use case for creating a new apartment
// This use case is responsible for creating a new apartment in the database
// It takes the apartment data as input and returns the unique ID of the created apartment
class CreateApartmentUseCase {
  final DbRepository _repository;

  CreateApartmentUseCase(this._repository);

  // Creates a new apartment in the database
  // Returns the unique ID of the created apartment
  Future<String> call({
    required String apartmentId,
    required String nickname,
    required String address,
    required String ownerId,
    required String rentType,
  }) async {
    final apartment = Apartment(
      apartmentId: apartmentId,
      nickname: nickname,
      address: address,
      rentType: RentType.values.firstWhere((e) => e.toString().split('.').last == rentType),
      ownerId: ownerId,
    );
    return await _repository.addApartment(apartment);
  }
}
