import 'package:realstatemanager/domain/models/apartment.dart';
import 'package:realstatemanager/domain/repositories/db_repository.dart';

class GetApartmentByIdUseCase {
  final DbRepository _repository;
  GetApartmentByIdUseCase(this._repository);

  Future<Apartment> call(String apartmentId) async {
    return await _repository.getApartmentById(apartmentId);
  }
}
