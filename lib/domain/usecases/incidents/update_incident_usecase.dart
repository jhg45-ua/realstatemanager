import 'package:realstatemanager/domain/models/models.dart';
import 'package:realstatemanager/domain/repositories/db_repository.dart';

class UpdateIncidentUseCase {
  final DbRepository _repository;

  UpdateIncidentUseCase(this._repository);

  Future<void> updateIncidentState(String incidentId, IncidentState newState) async {
    final updateData = {
      'state': _mapStateToAppwrite(newState),
      if (newState == IncidentState.done)
        'resolveDate': DateTime.now().toIso8601String(),
    };

    await _repository.updateIncident(incidentId, updateData);
  }

  // Método auxiliar para mapear el estado del enum a los valores de Appwrite
  String _mapStateToAppwrite(IncidentState state) {
    switch (state) {
      case IncidentState.todo:
        return 'todo';
      case IncidentState.inProgress:
        return 'in_progress';
      case IncidentState.done:
        return 'done';
    }
  }

  Future<void> updateIncidentDescription(String incidentId, String description) async {
    await _repository.updateIncident(incidentId, {'description': description});
  }

  Future<void> assignOperator(String incidentId, String operatorId) async {
    await _repository.updateIncident(incidentId, {'operatorId': operatorId});
  }
}
