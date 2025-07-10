import 'package:realstatemanager/domain/models/models.dart';

abstract class DbRepository {
  Future<String> addUser(User user);
  Future<void> addOwner(Owner owner, String userId);
  Future<void> addMaintenanceCompany(MaintenanceCompany company, String userId);
  Future<void> addOperator(Operator operator, String userId);
  Future<Map<String, dynamic>> getUserById(String userId);
  Future<Map<String, dynamic>> getOwnerById(String ownerId);
  Future<Map<String, dynamic>> getCompanyById(String userId);
  Future<Map<String, dynamic>> getOperatorById(String userId);
  
  // Métodos para actualizar datos
  Future<void> updateUser(String userId, Map<String, dynamic> userData);
  Future<void> updateOwner(String userId, Map<String, dynamic> ownerData);
  Future<void> updateCompany(String userId, Map<String, dynamic> companyData);
  Future<void> updateOperator(String userId, Map<String, dynamic> operatorData);
  
  // Métodos para apartamentos
  Future<String> addApartment(Apartment apartment);
  Future<List<Apartment>> getAllApartments();
  Future<List<Apartment>> getApartmentsByOwner(String ownerId);
  Future<Apartment> getApartmentById(String apartmentId);
  
  // Métodos para incidencias
  Future<String> addIncident(Incident incident);
  Future<List<Incident>> getIncidentsByApartment(String apartmentId);
  Future<List<Incident>> getIncidentsByCompany(String companyId);
  Future<List<Incident>> getIncidentsByOperator(String operatorId);
  Future<List<Incident>> getIncidentsByOwner(String ownerId);
  Future<void> updateIncident(String incidentId, Map<String, dynamic> incidentData);
  Future<Incident> getIncidentById(String incidentId);
  Future<List<Incident>> getAllIncidents();
}
