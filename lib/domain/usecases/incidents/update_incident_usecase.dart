import 'package:realstatemanager/domain/models/models.dart';
import 'package:realstatemanager/domain/repositories/db_repository.dart';

// Use case for updating an incident
// This use case is responsible for updating an incident in the database
// It takes the incident ID and new state as input and returns the updated incident data
class UpdateIncidentUseCase {
  final DbRepository _repository;

  UpdateIncidentUseCase(this._repository);

  // Updates the state of an incident
  // Returns the updated incident data
  Future<void> updateIncidentState(String incidentId, IncidentState newState) async {
    final updateData = {
      'state': _mapStateToAppwrite(newState),
      if (newState == IncidentState.done)
        'resolveDate': DateTime.now().toIso8601String(),
    };

    await _repository.updateIncident(incidentId, updateData);
  }

  // Helper method to map the state of the enum to the values of Appwrite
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

  // Updates the description of an incident
  // Returns the updated incident data
  Future<void> updateIncidentDescription(String incidentId, String description) async {
    await _repository.updateIncident(incidentId, {'description': description});
  }

  // Assigns an operator to an incident
  // Returns the updated incident data
  Future<void> assignOperator(String incidentId, String operatorId) async {
    await _repository.updateIncident(incidentId, {'operatorId': operatorId});
  }
}
