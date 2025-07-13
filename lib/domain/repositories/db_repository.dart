import 'package:realstatemanager/domain/models/models.dart';

/// Abstract repository interface for database operations
/// Defines the contract for all database-related functionality in the application
/// Implementations should handle CRUD operations for all domain entities
abstract class DbRepository {
  // ==================== USER MANAGEMENT ====================
  
  /// Adds a new user to the database
  /// Returns the unique ID of the created user
  Future<String> addUser(User user);
  
  /// Adds owner-specific data linked to a user account
  Future<void> addOwner(Owner owner, String userId);
  
  /// Adds maintenance company data linked to a user account
  Future<void> addMaintenanceCompany(MaintenanceCompany company, String userId);
  
  /// Adds operator data linked to a user account
  Future<void> addOperator(Operator operator, String userId);
  
  /// Retrieves user data by user ID
  Future<Map<String, dynamic>> getUserById(String userId);
  
  /// Retrieves owner data by owner ID
  Future<Map<String, dynamic>> getOwnerById(String ownerId);
  
  /// Retrieves maintenance company data by user ID
  Future<Map<String, dynamic>> getCompanyById(String userId);
  
  /// Retrieves operator data by user ID
  Future<Map<String, dynamic>> getOperatorById(String userId);
  
  // ==================== UPDATE OPERATIONS ====================
  
  /// Updates user information
  Future<void> updateUser(String userId, Map<String, dynamic> userData);
  
  /// Updates owner-specific information
  Future<void> updateOwner(String userId, Map<String, dynamic> ownerData);
  
  /// Updates maintenance company information
  Future<void> updateCompany(String userId, Map<String, dynamic> companyData);
  
  /// Updates operator information
  Future<void> updateOperator(String userId, Map<String, dynamic> operatorData);
  
  // ==================== APARTMENT MANAGEMENT ====================
  
  /// Adds a new apartment to the database
  /// Returns the unique ID of the created apartment
  Future<String> addApartment(Apartment apartment);
  
  /// Retrieves all apartments in the system
  Future<List<Apartment>> getAllApartments();
  
  /// Retrieves all apartments owned by a specific owner
  Future<List<Apartment>> getApartmentsByOwner(String ownerId);
  
  /// Retrieves a specific apartment by its ID
  Future<Apartment> getApartmentById(String apartmentId);
  
  // ==================== INCIDENT MANAGEMENT ====================
  
  /// Adds a new incident to the database
  /// Returns the unique ID of the created incident
  Future<String> addIncident(Incident incident);
  
  /// Retrieves all incidents for a specific apartment
  Future<List<Incident>> getIncidentsByApartment(String apartmentId);
  
  /// Retrieves all incidents assigned to a specific maintenance company
  Future<List<Incident>> getIncidentsByCompany(String companyId);
  
  /// Retrieves all incidents assigned to a specific operator
  Future<List<Incident>> getIncidentsByOperator(String operatorId);
  
  /// Retrieves all incidents for apartments owned by a specific owner
  Future<List<Incident>> getIncidentsByOwner(String ownerId);

  /// Updates an existing incident in the database
  Future<void> updateIncident(String incidentId, Map<String, dynamic> incidentData);
  
  /// Retrieves a specific incident by its ID
  Future<Incident> getIncidentById(String incidentId);

  /// Retrieves all incidents in the system
  Future<List<Incident>> getAllIncidents();
}
