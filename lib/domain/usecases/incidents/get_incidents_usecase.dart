import 'package:realstatemanager/domain/models/models.dart';
import 'package:realstatemanager/domain/repositories/db_repository.dart';

// Use case for getting incidents
// This use case is responsible for getting incidents from the database
// It takes the incident ID as input and returns the incident data
class GetIncidentsUseCase {
  final DbRepository _repository;

  GetIncidentsUseCase(this._repository);

  // Gets all incidents from the database
  // Returns a list of all incidents
  Future<List<Incident>> getAllIncidents() async {
    return await _repository.getAllIncidents();
  }

  // Gets incidents by apartment
  // Returns a list of incidents by apartment
  Future<List<Incident>> getIncidentsByApartment(String apartmentId) async {
    return await _repository.getIncidentsByApartment(apartmentId);
  }

  // Gets incidents by company
  // Returns a list of incidents by company
  Future<List<Incident>> getIncidentsByCompany(String companyId) async {
    return await _repository.getIncidentsByCompany(companyId);
  }

  // Gets incidents by operator
  // Returns a list of incidents by operator
  Future<List<Incident>> getIncidentsByOperator(String operatorId) async {
    return await _repository.getIncidentsByOperator(operatorId);
  }

  // Gets incidents by owner
  // Returns a list of incidents by owner
  Future<List<Incident>> getIncidentsByOwner(String ownerId) async {
    return await _repository.getIncidentsByOwner(ownerId);
  }

  // Gets an incident by its ID
  // Returns the incident data
  Future<Incident> getIncidentById(String incidentId) async {
    return await _repository.getIncidentById(incidentId);
  }
}
