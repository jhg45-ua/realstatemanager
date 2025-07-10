import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart' as appwrite_models;
import 'package:logging/logging.dart';

import 'package:realstatemanager/confg/appwrite_provider.dart';
import 'package:realstatemanager/confg/logging_config.dart';
import 'package:realstatemanager/domain/models/models.dart';
import 'package:realstatemanager/domain/repositories/db_repository.dart';

class DbRepositoryImpl extends DbRepository {
  static final Logger _logger = LoggingConfig.getLogger('DbRepositoryImpl');
  final Databases database;

  DbRepositoryImpl(this.database);
  
  /// Patrón genérico para operaciones UPDATE simples
  Future<void> _updateEntity(String collectionId, String documentId, Map<String, dynamic> data) =>
    _execute('actualizar ${collectionId.split('_').first}', () => 
      _update(collectionId, documentId, data));
  
  // ==================== GENERIC CRUD HELPERS ====================
  
  /// Patrón genérico para operaciones ADD con userId
  Future<void> _addEntityWithUserId(String collectionId, Map<String, dynamic> data) =>
    _execute('agregar ${collectionId.split('_').first}', () async {
      _logger.fine('[DB] Datos para agregar: $data');
      final id = await _create(collectionId, null, data);
      _logger.info('[DB] Documento agregado con ID: $id');
    });
  
  /// Patrón genérico para operaciones GET por userId
  Future<Map<String, dynamic>> _getEntityByUserId(String collectionId, String userId) =>
    _execute('obtener ${collectionId.split('_').first}', () async {
      // Con la nueva arquitectura, el documentId es igual al userId
      _logger.fine('[DB] Buscando documento por userId: $userId en $collectionId');
      final doc = await _getOne(collectionId, userId);
      _logger.fine('[DB] Documento encontrado: ${doc.data}');
      return doc.data;
    });
  
  /// Patrón genérico para operaciones UPDATE por userId
  Future<void> _updateEntityByUserId(String collectionId, String userId, Map<String, dynamic> data) =>
    _execute('actualizar ${collectionId.split('_').first}', () async {
      // Con la nueva arquitectura, el documentId es igual al userId
      _logger.fine('[DB] Actualizando documento userId: $userId en $collectionId con data: $data');
      await _update(collectionId, userId, data);
      _logger.info('[DB] Documento actualizado para userId: $userId');
    });
  
  /// Patrón genérico para obtener listas filtradas
  Future<List<T>> _getFilteredList<T>(
    String collectionId, 
    String filterField, 
    String filterValue,
    T Function(appwrite_models.Document) mapper
  ) => _execute('obtener lista filtrada de ${collectionId.split('_').first}', () async {
    _logger.fine('[DB] Filtrando en $collectionId por $filterField=$filterValue');
    final docs = await _getMany(collectionId, [Query.equal(filterField, filterValue)]);
    _logger.fine('[DB] Documentos encontrados: ${docs.length}');
    return docs.map(mapper).toList();
  });
  
  // ==================== CORE DATABASE OPERATIONS ====================
  
  /// Ejecuta operaciones de base de datos con manejo de errores unificado
  Future<T> _execute<T>(String operation, Future<T> Function() dbOperation) async {
    try {
      _logger.info('[DB] Iniciando operación: $operation');
      final result = await dbOperation();
      _logger.info('[DB] Operación "$operation" completada con éxito. Resultado: '
          '${result is Map || result is List ? '' : result.toString()}');
      return result;
    } catch (e, stack) {
      final errorMsg = e is AppwriteException ? e.message ?? 'Unknown Appwrite error' : e.toString();
      _logger.severe('[DB] Error en $operation: $errorMsg', e, stack);
      throw Exception('Error en $operation: $errorMsg');
    }
  }
  
  /// Operación genérica para crear documentos
  Future<String> _create(String collectionId, String? documentId, Map<String, dynamic> data) async {
    _logger.fine('[DB] Creando documento en $collectionId con data: $data');
    final response = await database.createDocument(
      databaseId: AppwriteConstants.databaseId,
      collectionId: collectionId,
      documentId: documentId ?? ID.unique(),
      data: data,
    );
    _logger.fine('[DB] Documento creado con ID: ${response.$id}');
    return response.$id;
  }
  
  /// Operación genérica para obtener documentos con filtros opcionales
  Future<List<appwrite_models.Document>> _getMany(String collectionId, [List<String>? queries]) async {
    _logger.fine('[DB] Listando documentos en $collectionId con queries: $queries');
    final response = await database.listDocuments(
      databaseId: AppwriteConstants.databaseId,
      collectionId: collectionId,
      queries: queries ?? [],
    );
    _logger.fine('[DB] Documentos listados: ${response.documents.length}');
    return response.documents;
  }
  
  /// Operación genérica para obtener un documento por ID
  Future<appwrite_models.Document> _getOne(String collectionId, String documentId) async {
    _logger.fine('[DB] Obteniendo documento $documentId de $collectionId');
    final doc = await database.getDocument(
      databaseId: AppwriteConstants.databaseId,
      collectionId: collectionId,
      documentId: documentId,
    );
    _logger.fine('[DB] Documento obtenido: ${doc.data}');
    return doc;
  }
  
  /// Operación genérica para actualizar documentos
  Future<void> _update(String collectionId, String documentId, Map<String, dynamic> data) async {
    _logger.fine('[DB] Actualizando documento $documentId en $collectionId con data: $data');
    await database.updateDocument(
      databaseId: AppwriteConstants.databaseId,
      collectionId: collectionId,
      documentId: documentId,
      data: data,
    );
    _logger.fine('[DB] Documento $documentId actualizado en $collectionId');
  }
  
  /// Busca un documento por userId (patrón común en la app)
  Future<appwrite_models.Document> _findByUserId(String collectionId, String userId) async {
    final docs = await _getMany(collectionId, [Query.equal('userId', userId)]);
    if (docs.isEmpty) throw Exception('Documento no encontrado para userId: $userId');
    return docs.first;
  }
  
  // ==================== DATA MAPPERS ====================
  
  /// Extrae ID de relaciones expandidas de Appwrite
  String _extractId(dynamic value) => value is Map<String, dynamic> 
      ? value['\$id'] as String? ?? '' 
      : value as String? ?? '';
  
  /// Mapea estados de incidencia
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
  
  /// Convierte documentos a modelos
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
  });
  
  // ==================== USER OPERATIONS ====================
  
  @override
  Future<String> addUser(User user) => _execute('agregar usuario', () => 
    _create(AppwriteConstants.usersCollectionId, user.userId, {
      'name': user.name,
      'email': user.email,
      'password': user.password,
      'userType': user.userType.name,
      'creationDate': user.creationDate.toIso8601String(),
      'updateDate': user.updateDate.toIso8601String(),
    }));

  @override
  Future<Map<String, dynamic>> getUserById(String userId) => _execute('obtener usuario', () async {
    final doc = await _getOne(AppwriteConstants.usersCollectionId, userId);
    return doc.data;
  });

  @override
  Future<void> updateUser(String userId, Map<String, dynamic> userData) => 
    _updateEntity(AppwriteConstants.usersCollectionId, userId, userData);
  
  // ==================== PROFILE OPERATIONS ====================
  
  @override
  Future<void> addOwner(Owner owner, String userId) => 
    _execute('agregar propietario', () => 
      _create(AppwriteConstants.ownersCollectionId, userId, {
        'address': owner.address,
        'phone': owner.phone,
        'userId': userId,
      }));

  @override
  Future<Map<String, dynamic>> getOwnerById(String userId) => 
    _getEntityByUserId(AppwriteConstants.ownersCollectionId, userId);

  @override
  Future<void> updateOwner(String userId, Map<String, dynamic> ownerData) => 
    _updateEntityByUserId(AppwriteConstants.ownersCollectionId, userId, ownerData);

  @override
  Future<void> addMaintenanceCompany(MaintenanceCompany company, String userId) => 
    _execute('agregar empresa de mantenimiento', () => 
      _create(AppwriteConstants.companiesCollectionId, userId, {
        'companyName': company.companyName,
        'address': company.address,
        'phone': company.phone,
        'userId': userId,
      }));

  @override
  Future<Map<String, dynamic>> getCompanyById(String userId) => 
    _getEntityByUserId(AppwriteConstants.companiesCollectionId, userId);

  @override
  Future<void> updateCompany(String userId, Map<String, dynamic> companyData) => 
    _updateEntityByUserId(AppwriteConstants.companiesCollectionId, userId, companyData);

  @override
  Future<void> addOperator(Operator operator, String userId) => 
    _execute('agregar operador', () => 
      _create(AppwriteConstants.operatorsCollectionId, userId, {
        'userId': userId,
        'companyId': operator.companyId,
        'phone': operator.phone,
      }));

  @override
  Future<Map<String, dynamic>> getOperatorById(String userId) => 
    _getEntityByUserId(AppwriteConstants.operatorsCollectionId, userId);

  @override
  Future<void> updateOperator(String userId, Map<String, dynamic> operatorData) => 
    _updateEntityByUserId(AppwriteConstants.operatorsCollectionId, userId, operatorData);
  
  // ==================== APARTMENT OPERATIONS ====================
  
  @override
  Future<String> addApartment(Apartment apartment) => _execute('agregar apartamento', () =>
    _create(AppwriteConstants.apartmentsCollectionId, apartment.apartmentId, {
      'nickname': apartment.nickname,
      'address': apartment.address,
      'rentType': apartment.rentType.toString().split('.').last,
      'ownerId': apartment.ownerId,
    }));

  @override
  Future<List<Apartment>> getAllApartments() => _execute('obtener apartamentos', () async {
    final docs = await _getMany(AppwriteConstants.apartmentsCollectionId);
    return docs.map(_toApartment).toList();
  });

  @override
  Future<List<Apartment>> getApartmentsByOwner(String ownerId) => 
    _execute('obtener apartamentos por propietario', () async {
      final docs = await _getMany(AppwriteConstants.apartmentsCollectionId, [Query.equal('ownerId', ownerId)]);
      return docs.map(_toApartment).toList();
    });

  @override
  Future<Apartment> getApartmentById(String apartmentId) => _execute('obtener apartamento', () async {
    final doc = await _getOne(AppwriteConstants.apartmentsCollectionId, apartmentId);
    return _toApartment(doc);
  });
  
  // ==================== INCIDENT OPERATIONS ====================
  
  @override
  Future<String> addIncident(Incident incident) => _execute('agregar incidencia', () =>
    _create(AppwriteConstants.incidentsCollectionId, null, {
      'description': incident.description,
      'state': _mapStateToAppwrite(incident.state),
      'reportDate': incident.reportDate.toIso8601String(),
      'resolveDate': incident.resolveDate?.toIso8601String(),
      'apartmentId': incident.apartmentId,
      'companyId': incident.companyId,
      'operatorId': incident.operatorId,
    }));

  @override
  Future<List<Incident>> getAllIncidents() => _execute('obtener incidencias', () async {
    final docs = await _getMany(AppwriteConstants.incidentsCollectionId);
    return docs.map(_toIncident).toList();
  });

  @override
  Future<List<Incident>> getIncidentsByApartment(String apartmentId) => 
    _getFilteredList(AppwriteConstants.incidentsCollectionId, 'apartmentId', apartmentId, _toIncident);

  @override
  Future<List<Incident>> getIncidentsByCompany(String companyId) => 
    _getFilteredList(AppwriteConstants.incidentsCollectionId, 'companyId', companyId, _toIncident);

  @override
  Future<List<Incident>> getIncidentsByOperator(String operatorId) => 
    _getFilteredList(AppwriteConstants.incidentsCollectionId, 'operatorId', operatorId, _toIncident);

  @override
  Future<List<Incident>> getIncidentsByOwner(String userId) => 
    _execute('obtener incidencias por propietario', () async {
      // Con la nueva arquitectura, userId = ownerId, así que podemos buscar directamente
      final apartments = await getApartmentsByOwner(userId);
      
      final apartmentIds = apartments.map((apartment) => apartment.apartmentId).toList();
      
      if (apartmentIds.isEmpty) {
        return <Incident>[];
      }
      
      // Luego obtener todas las incidencias para esos apartamentos
      final List<Incident> allIncidents = [];
      for (final apartmentId in apartmentIds) {
        final incidents = await getIncidentsByApartment(apartmentId);
        allIncidents.addAll(incidents);
      }
      
      // Ordenar por fecha de reporte (más recientes primero)
      allIncidents.sort((a, b) => b.reportDate.compareTo(a.reportDate));
      
      return allIncidents;
    });

  @override
  Future<Incident> getIncidentById(String incidentId) => _execute('obtener incidencia', () async {
    final doc = await _getOne(AppwriteConstants.incidentsCollectionId, incidentId);
    return _toIncident(doc);
  });

  @override
  Future<void> updateIncident(String incidentId, Map<String, dynamic> incidentData) => 
    _updateEntity(AppwriteConstants.incidentsCollectionId, incidentId, incidentData);
}
