import 'package:realstatemanager/domain/models/models.dart';
import 'package:realstatemanager/domain/repositories/db_repository.dart';

class CreateIncidentUseCase {
  final DbRepository _repository;

  CreateIncidentUseCase(this._repository);

  Future<String> call({
    required String description,
    required String apartmentId,
    required String companyId,
    required String operatorId,
    List<String> imageIDs = const [],
  }) async {
    final incident = Incident(
      incidentId: '', // Se generará automáticamente en el repositorio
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
