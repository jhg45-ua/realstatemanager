import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart' as appwrite_models;
import 'package:logging/logging.dart';

import 'package:realstatemanager/confg/appwrite_provider.dart';
import 'package:realstatemanager/confg/logging_config.dart';
import 'package:realstatemanager/domain/models/models.dart';
import 'package:realstatemanager/domain/repositories/db_repository.dart';

// Implementation of the database repository using Appwrite as the backend
// Provides CRUD operations for all domain entities with unified error handling
class DbRepositoryImpl extends DbRepository {
  static final Logger _logger = LoggingConfig.getLogger('DbRepositoryImpl'); // Logger for this class
  final Databases database; // Appwrite database instance

  DbRepositoryImpl(this.database);
  
  // Generic pattern for simple UPDATE operations
  // Provides a consistent interface for updating any entity type
  Future<void> _updateEntity(String collectionId, String documentId, Map<String, dynamic> data) =>
    _execute('update ${collectionId.split('_').first}', () => 
      _update(collectionId, documentId, data));
  
  // ==================== GENERIC CRUD HELPERS ====================
  
  // Generic pattern for GET operations by userId
  // Used to retrieve user-specific data from any collection
  Future<Map<String, dynamic>> _getEntityByUserId(String collectionId, String userId) =>
    _execute('get ${collectionId.split('_').first}', () async {
      // With the new architecture, documentId is equal to userId
      _logger.fine('[DB] Searching document by userId: $userId in $collectionId');
      final doc = await _getOne(collectionId, userId);
      _logger.fine('[DB] Document found: ${doc.data}');
      return doc.data;
    });
  
  // Generic pattern for UPDATE operations by userId
  Future<void> _updateEntityByUserId(String collectionId, String userId, Map<String, dynamic> data) =>
    _execute('update ${collectionId.split('_').first}', () async {
      // With the new architecture, documentId is equal to userId
      _logger.fine('[DB] Updating document userId: $userId in $collectionId with data: $data');
      await _update(collectionId, userId, data);
      _logger.info('[DB] Document updated for userId: $userId');
    });
  
  // Generic pattern to get filtered lists
  Future<List<T>> _getFilteredList<T>(String collectionId, String filterField, String filterValue,
    T Function(appwrite_models.Document) mapper
  ) => _execute('get filtered list of ${collectionId.split('_').first}', () async {
    _logger.fine('[DB] Filtering in $collectionId by $filterField=$filterValue');
    final docs = await _getMany(collectionId, [Query.equal(filterField, filterValue)]);
    _logger.fine('[DB] Documents found: ${docs.length}');
    return docs.map(mapper).toList();
  });
  
  // ==================== CORE DATABASE OPERATIONS ====================
  
  // Executes database operations with unified error handling and logging
  // Provides consistent error handling across all database operations
  Future<T> _execute<T>(String operation, Future<T> Function() dbOperation) async {
    try {
      _logger.info('[DB] Starting operation: $operation');
      final result = await dbOperation();
      _logger.info('[DB] Operation "$operation" completed successfully. Result: '
          '${result is Map || result is List ? '' : result.toString()}');
      return result;
    } catch (e, stack) {
      final errorMsg = e is AppwriteException ? e.message ?? 'Unknown Appwrite error' : e.toString();
      _logger.severe('[DB] Error in $operation: $errorMsg', e, stack);
      throw Exception('Error in $operation: $errorMsg');
    }
  }
  
  // Generic operation to create documents in any collection
  // Returns the ID of the created document
  Future<String> _create(String collectionId, String? documentId, Map<String, dynamic> data) async {
    _logger.fine('[DB] Creating document in $collectionId with data: $data');
    final response = await database.createDocument(
      databaseId: AppwriteConstants.databaseId,
      collectionId: collectionId,
      documentId: documentId ?? ID.unique(),
      data: data,
    );
    _logger.fine('[DB] Document created with ID: ${response.$id}');
    return response.$id;
  }
  
  // Generic operation to retrieve multiple documents with optional filtering
  // Returns a list of documents matching the specified queries
  Future<List<appwrite_models.Document>> _getMany(String collectionId, [List<String>? queries]) async {
    _logger.fine('[DB] Listing documents in $collectionId with queries: $queries');
    final response = await database.listDocuments(
      databaseId: AppwriteConstants.databaseId,
      collectionId: collectionId,
      queries: queries ?? [],
    );
    _logger.fine('[DB] Documents listed: ${response.documents.length}');
    return response.documents;
  }
  
  // Generic operation to get a document by ID
  Future<appwrite_models.Document> _getOne(String collectionId, String documentId) async {
    _logger.fine('[DB] Getting document $documentId from $collectionId');
    final doc = await database.getDocument(
      databaseId: AppwriteConstants.databaseId,
      collectionId: collectionId,
      documentId: documentId,
    );
    _logger.fine('[DB] Document obtained: ${doc.data}');
    return doc;
  }
  
  // Generic operation to update documents
  Future<void> _update(String collectionId, String documentId, Map<String, dynamic> data) async {
    _logger.fine('[DB] Updating document $documentId in $collectionId with data: $data');
    await database.updateDocument(
      databaseId: AppwriteConstants.databaseId,
      collectionId: collectionId,
      documentId: documentId,
      data: data,
    );
    _logger.fine('[DB] Document $documentId updated in $collectionId');
  }
  
  
  // ==================== DATA MAPPERS ====================
  
  // Extracts expanded relationship IDs from Appwrite
  String _extractId(dynamic value) => value is Map<String, dynamic> 
      ? value['\$id'] as String? ?? '' 
      : value as String? ?? '';
  
  // Maps incident states to Appwrite
  String _mapStateToAppwrite(IncidentState state) => {
    IncidentState.todo: 'todo',
    IncidentState.inProgress: 'in_progress',
    IncidentState.done: 'done',
  }[state]!;
  
  IncidentState _mapStateFromAppwrite(String state) => {
    'todo': IncidentState.todo,
    'in_progress': IncidentState.inProgress,
    'done': IncidentState.done,
  }[state] ?? IncidentState.todo;
  
  // Converts documents to models
  Apartment _toApartment(appwrite_models.Document doc) => Apartment.fromJson({
    'apartmentId': doc.$id,
    'nickname': doc.data['nickname'] ?? '',
    'address': doc.data['address'] ?? '',
    'rentType': doc.data['rentType'] ?? 'other',
    'ownerId': _extractId(doc.data['ownerId']),
  });
  
  Incident _toIncident(appwrite_models.Document doc) => Incident.fromJson({
    'incidentId': doc.$id,
    'description': doc.data['description'] ?? '',
    'state': _mapStateFromAppwrite(doc.data['state'] ?? 'todo'),
    'reportDate': doc.data['reportDate'] ?? DateTime.now().toIso8601String(),
    'resolveDate': doc.data['resolveDate'],
    'apartmentId': _extractId(doc.data['apartmentId']),
    'companyId': _extractId(doc.data['companyId']),
    'operatorId': _extractId(doc.data['operatorId']),
    'imageID': doc.data['imageID'] ?? [],
  });
  
  // ==================== USER OPERATIONS ====================
  
  @override
  Future<String> addUser(User user) => _execute('add user', () => 
    _create(AppwriteConstants.usersCollectionId, user.userId, {
      'name': user.name,
      'email': user.email,
      'password': user.password,
      'userType': user.userType.name,
      'creationDate': user.creationDate.toIso8601String(),
      'updateDate': user.updateDate.toIso8601String(),
    }));

  @override
  Future<Map<String, dynamic>> getUserById(String userId) => _execute('get user', () async {
    final doc = await _getOne(AppwriteConstants.usersCollectionId, userId);
    return doc.data;
  });

  @override
  Future<void> updateUser(String userId, Map<String, dynamic> userData) => 
    _updateEntity(AppwriteConstants.usersCollectionId, userId, userData);
  
  // ==================== PROFILE OPERATIONS ====================
  
  // Adds an owner to the database
  @override
  Future<void> addOwner(Owner owner, String userId) => 
    _execute('add owner', () => 
      _create(AppwriteConstants.ownersCollectionId, userId, {
        'address': owner.address,
        'phone': owner.phone,
        'userId': userId,
      }));

  // Gets an owner from the database
  @override
  Future<Map<String, dynamic>> getOwnerById(String userId) => 
    _getEntityByUserId(AppwriteConstants.ownersCollectionId, userId);

  // Updates an owner in the database
  @override
  Future<void> updateOwner(String userId, Map<String, dynamic> ownerData) => 
    _updateEntityByUserId(AppwriteConstants.ownersCollectionId, userId, ownerData);

  // Adds a maintenance company to the database
  @override
  Future<void> addMaintenanceCompany(MaintenanceCompany company, String userId) => 
    _execute('add maintenance company', () => 
      _create(AppwriteConstants.companiesCollectionId, userId, {
        'companyName': company.companyName,
        'address': company.address,
        'phone': company.phone,
        'userId': userId,
      }));

  // Gets a maintenance company from the database
  @override
  Future<Map<String, dynamic>> getCompanyById(String userId) => 
    _getEntityByUserId(AppwriteConstants.companiesCollectionId, userId);

  // Updates a maintenance company in the database
  @override
  Future<void> updateCompany(String userId, Map<String, dynamic> companyData) => 
    _updateEntityByUserId(AppwriteConstants.companiesCollectionId, userId, companyData);

  // Adds an operator to the database
  @override
  Future<void> addOperator(Operator operator, String userId) => 
    _execute('add operator', () => 
      _create(AppwriteConstants.operatorsCollectionId, userId, {
        'userId': userId,
        'companyId': operator.companyId,
        'phone': operator.phone,
      }));

  // Gets an operator from the database
  @override
  Future<Map<String, dynamic>> getOperatorById(String userId) => 
    _getEntityByUserId(AppwriteConstants.operatorsCollectionId, userId);

  // Updates an operator in the database
  @override
  Future<void> updateOperator(String userId, Map<String, dynamic> operatorData) => 
    _updateEntityByUserId(AppwriteConstants.operatorsCollectionId, userId, operatorData);
  
  // ==================== APARTMENT OPERATIONS ====================
  
  // Adds an apartment to the database
  @override
  Future<String> addApartment(Apartment apartment) => _execute('add apartment', () =>
    _create(AppwriteConstants.apartmentsCollectionId, apartment.apartmentId, {
      'nickname': apartment.nickname,
      'address': apartment.address,
      'rentType': apartment.rentType.toString().split('.').last,
      'ownerId': apartment.ownerId,
    }));

  // Gets all apartments from the database
  @override
  Future<List<Apartment>> getAllApartments() => _execute('get apartments', () async {
    final docs = await _getMany(AppwriteConstants.apartmentsCollectionId);
    return docs.map(_toApartment).toList();
  });

  // Gets apartments by owner from the database
  @override
  Future<List<Apartment>> getApartmentsByOwner(String ownerId) => 
    _execute('get apartments by owner', () async {
      final docs = await _getMany(AppwriteConstants.apartmentsCollectionId, [Query.equal('ownerId', ownerId)]);
      return docs.map(_toApartment).toList();
    });

  // Gets an apartment by id from the database
  @override
  Future<Apartment> getApartmentById(String apartmentId) => _execute('get apartment', () async {
    final doc = await _getOne(AppwriteConstants.apartmentsCollectionId, apartmentId);
    return _toApartment(doc);
  });
  
  // ==================== INCIDENT OPERATIONS ====================
  
  // Adds an incident to the database
  @override
  Future<String> addIncident(Incident incident) => _execute('add incident', () =>
    _create(AppwriteConstants.incidentsCollectionId, null, {
      'description': incident.description,
      'state': _mapStateToAppwrite(incident.state),
      'reportDate': incident.reportDate.toIso8601String(),
      'resolveDate': incident.resolveDate?.toIso8601String(),
      'apartmentId': incident.apartmentId,
      'companyId': incident.companyId,
      'operatorId': incident.operatorId,
      'imageID': incident.imageID,
    }));

  // Gets all incidents from the database
  @override
  Future<List<Incident>> getAllIncidents() => _execute('get incidents', () async {
    final docs = await _getMany(AppwriteConstants.incidentsCollectionId);
    return docs.map(_toIncident).toList();
  });

  // Gets incidents by apartment from the database
  @override
  Future<List<Incident>> getIncidentsByApartment(String apartmentId) => 
    _getFilteredList(AppwriteConstants.incidentsCollectionId, 'apartmentId', apartmentId, _toIncident);

  // Gets incidents by company from the database
  @override
  Future<List<Incident>> getIncidentsByCompany(String companyId) => 
    _getFilteredList(AppwriteConstants.incidentsCollectionId, 'companyId', companyId, _toIncident);

  // Gets incidents by operator from the database
  @override
  Future<List<Incident>> getIncidentsByOperator(String operatorId) => 
    _getFilteredList(AppwriteConstants.incidentsCollectionId, 'operatorId', operatorId, _toIncident);

  // Gets incidents by owner from the database
  @override
  Future<List<Incident>> getIncidentsByOwner(String userId) => 
    _execute('get incidents by owner', () async {
      // With the new architecture, userId = ownerId, so we can search directly
      final apartments = await getApartmentsByOwner(userId);
      final apartmentIds = apartments.map((apartment) => apartment.apartmentId).toList();
      if (apartmentIds.isEmpty) {
        return <Incident>[];
      }
      // Then get all incidents for those apartments
      final List<Incident> allIncidents = [];
      for (final apartmentId in apartmentIds) {
        final incidents = await getIncidentsByApartment(apartmentId);
        allIncidents.addAll(incidents);
      }
      // Sort by report date (most recent first)
      allIncidents.sort((a, b) => b.reportDate.compareTo(a.reportDate));
      return allIncidents;
    });

  // Gets an incident by id from the database
  @override
  Future<Incident> getIncidentById(String incidentId) => _execute('get incident', () async {
    final doc = await _getOne(AppwriteConstants.incidentsCollectionId, incidentId);
    return _toIncident(doc);
  });

  // Updates an incident in the database
  @override
  Future<void> updateIncident(String incidentId, Map<String, dynamic> incidentData) => 
    _updateEntity(AppwriteConstants.incidentsCollectionId, incidentId, incidentData);
}
