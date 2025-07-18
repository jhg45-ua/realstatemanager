import 'package:realstatemanager/domain/models/models.dart';
import 'package:realstatemanager/domain/repositories/db_repository.dart';

// Use case for creating an incident
// This use case is responsible for creating an incident in the database
// It takes the incident data as input and returns the incident ID
class CreateIncidentUseCase {
  final DbRepository _repository;

  CreateIncidentUseCase(this._repository);

  // Creates an incident in the database
  // Returns the incident ID
  Future<String> call({
    required String description,
    required String apartmentId,
    required String companyId,
    required String operatorId,
    List<String> imageIDs = const [],
  }) async {
    final incident = Incident(
      incidentId: '', // Will be generated automatically in the repository
      description: description,
      state: IncidentState.todo,
      reportDate: DateTime.now(),
      apartmentId: apartmentId,
      companyId: companyId,
      operatorId: operatorId,
      imageID: imageIDs,
    );

    return await _repository.addIncident(incident);
  }
}
