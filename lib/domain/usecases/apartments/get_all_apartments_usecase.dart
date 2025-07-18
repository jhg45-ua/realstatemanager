import 'package:realstatemanager/domain/models/apartment.dart';
import 'package:realstatemanager/domain/repositories/db_repository.dart';

// Use case for getting all apartments
// This use case is responsible for getting all apartments from the database
// It returns a list of all apartments
class GetAllApartmentsUseCase {
  final DbRepository _repository;
  GetAllApartmentsUseCase(this._repository);

  // Gets all apartments from the database
  // Returns a list of all apartments
  Future<List<Apartment>> call() async {
    return await _repository.getAllApartments();
  }
}
