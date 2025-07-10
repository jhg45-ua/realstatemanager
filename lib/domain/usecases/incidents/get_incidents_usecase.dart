import 'package:realstatemanager/domain/models/models.dart';
import 'package:realstatemanager/domain/repositories/db_repository.dart';

class GetIncidentsUseCase {
  final DbRepository _repository;

  GetIncidentsUseCase(this._repository);

  Future<List<Incident>> getAllIncidents() async {
    return await _repository.getAllIncidents();
  }

  Future<List<Incident>> getIncidentsByApartment(String apartmentId) async {
    return await _repository.getIncidentsByApartment(apartmentId);
  }

  Future<List<Incident>> getIncidentsByCompany(String companyId) async {
    return await _repository.getIncidentsByCompany(companyId);
  }

  Future<List<Incident>> getIncidentsByOperator(String operatorId) async {
    return await _repository.getIncidentsByOperator(operatorId);
  }

  Future<List<Incident>> getIncidentsByOwner(String ownerId) async {
    return await _repository.getIncidentsByOwner(ownerId);
  }

  Future<Incident> getIncidentById(String incidentId) async {
    return await _repository.getIncidentById(incidentId);
  }
}
