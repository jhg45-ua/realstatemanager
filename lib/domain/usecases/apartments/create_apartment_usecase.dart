import 'package:realstatemanager/domain/models/apartment.dart';
import 'package:realstatemanager/domain/repositories/db_repository.dart';

class CreateApartmentUseCase {
  final DbRepository _repository;

  CreateApartmentUseCase(this._repository);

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
