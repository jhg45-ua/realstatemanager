import 'package:realstatemanager/domain/models/apartment.dart';
import 'package:realstatemanager/domain/repositories/db_repository.dart';

class GetApartmentsByOwnerUseCase {
  final DbRepository _repository;
  GetApartmentsByOwnerUseCase(this._repository);

  Future<List<Apartment>> call(String ownerId) async {
    return await _repository.getApartmentsByOwner(ownerId);
  }
}
