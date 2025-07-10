import 'package:realstatemanager/domain/models/apartment.dart';
import 'package:realstatemanager/domain/repositories/db_repository.dart';

class GetAllApartmentsUseCase {
  final DbRepository _repository;
  GetAllApartmentsUseCase(this._repository);

  Future<List<Apartment>> call() async {
    return await _repository.getAllApartments();
  }
}
