import 'package:appwrite/appwrite.dart';
import 'package:logging/logging.dart';

import 'package:realstatemanager/confg/appwrite_provider.dart';
import 'package:realstatemanager/confg/logging_config.dart';
import 'package:realstatemanager/domain/models/models.dart';
import 'package:realstatemanager/domain/repositories/db_repository.dart';

class DbRepositoryImpl extends DbRepository {
  static final Logger _logger = LoggingConfig.getLogger('DbRepositoryImpl');
  final Databases database;

  DbRepositoryImpl(this.database);
  
  @override
  Future<String> addUser(User user) async {
    try {
      final response = await database.createDocument(
        databaseId: AppwriteConstants.databaseId, 
        collectionId: AppwriteConstants.usersCollectionId, 
        documentId: user.userId,
        data: {
          'name': user.name,
          'email': user.email,
          'password': user.password,
          'userType': user.userType.name,
          'creationDate': user.creationDate.toIso8601String(),
          'updateDate': user.updateDate.toIso8601String(),
        }
      );
      return response.$id;
    } on AppwriteException catch (e) {
      throw Exception(e.message);
    }
  }

  @override
  Future<void> addOwner(Owner owner, String userId) async {
    try {
      await database.createDocument(
        databaseId: AppwriteConstants.databaseId,
        collectionId: AppwriteConstants.ownersCollectionId,
        documentId: ID.unique(),
        data: {
          'address': owner.address,
          'phone': owner.phone,
          'userId': userId,
        }
      );
    } on AppwriteException catch (e) {
      throw Exception(e.message);
    }
  }

  @override
  Future<void> addMaintenanceCompany(MaintenanceCompany company, String userId) async {
    try {
      await database.createDocument(
        databaseId: AppwriteConstants.databaseId,
        collectionId: AppwriteConstants.companiesCollectionId,
        documentId: ID.unique(),
        data: {
          'companyName': company.companyName,
          'address': company.address,
          'phone': company.phone,
          'userId': userId,
        }
      );
    } on AppwriteException catch (e) {
      throw Exception(e.message);
    }
  }

  @override
  Future<void> addOperator(Operator operator, String userId) async {
    try {
      await database.createDocument(
        databaseId: AppwriteConstants.databaseId,
        collectionId: AppwriteConstants.operatorsCollectionId,
        documentId: ID.unique(),
        data: {
          'userId': userId, // Guardar como string simple
          'companyId': operator.companyId, // Ahora siempre será un string (puede ser vacío)
          'phone': operator.phone,
        }
      );
    } on AppwriteException catch (e) {
      throw Exception(e.message);
    }
  }

  @override
  Future<Map<String, dynamic>> getUserById(String userId) async {
    try {
      final response = await database.getDocument(
        databaseId: AppwriteConstants.databaseId,
        collectionId: AppwriteConstants.usersCollectionId,
        documentId: userId,
      );
      return response.data;
    } on AppwriteException catch (e) {
      throw Exception(e.message);
    }
  }

  @override
  Future<Map<String, dynamic>> getOwnerById(String userId) async {
    try {
      final response = await database.listDocuments(
        databaseId: AppwriteConstants.databaseId,
        collectionId: AppwriteConstants.ownersCollectionId,
        queries: [
          Query.equal('userId', userId),
        ],
      );
      
      if (response.documents.isEmpty) {
        throw Exception('No se encontró el propietario con userId: $userId');
      }
      
      return response.documents.first.data;
    } on AppwriteException catch (e) {
      throw Exception(e.message);
    }
  }

  @override
  Future<Map<String, dynamic>> getCompanyById(String userId) async {
    try {
      final response = await database.listDocuments(
        databaseId: AppwriteConstants.databaseId,
        collectionId: AppwriteConstants.companiesCollectionId,
        queries: [
          Query.equal('userId', userId),
        ],
      );
      
      if (response.documents.isEmpty) {
        throw Exception('No se encontró la compañía con userId: $userId');
      }
      
      return response.documents.first.data;
    } on AppwriteException catch (e) {
      throw Exception(e.message);
    }
  }

  @override
  Future<Map<String, dynamic>> getOperatorById(String userId) async {
    try {
      final response = await database.listDocuments(
        databaseId: AppwriteConstants.databaseId,
        collectionId: AppwriteConstants.operatorsCollectionId,
        queries: [
          Query.equal('userId', userId),
        ],
      );
      
      if (response.documents.isEmpty) {
        throw Exception('No se encontró el operador con userId: $userId');
      }
      
      return response.documents.first.data;
    } on AppwriteException catch (e) {  
      throw Exception(e.message);
    }
  }

  @override
  Future<void> updateUser(String userId, Map<String, dynamic> userData) async {
    try {
      if (userId.isEmpty) {
        throw Exception('UserId no puede estar vacío');
      }
      
      _logger.fine('Updating document with ID: $userId');
      _logger.fine('Data to update: $userData');
      _logger.fine('Collection: ${AppwriteConstants.usersCollectionId}');
      _logger.fine('Database: ${AppwriteConstants.databaseId}');
      
      final response = await database.updateDocument(
        databaseId: AppwriteConstants.databaseId,
        collectionId: AppwriteConstants.usersCollectionId,
        documentId: userId,
        data: userData,
      );
      
      _logger.info('Document updated successfully');
      _logger.fine('Update response: ${response.data}');
      
    } on AppwriteException catch (e) {
      _logger.warning('Appwrite error: ${e.message}');
      _logger.fine('Error code: ${e.code}');
      _logger.fine('Error type: ${e.type}');
      throw Exception('Error de Appwrite: ${e.message}');
    } catch (e) {
      _logger.severe('General error updating user: $e');
      throw Exception('Error al actualizar usuario: $e');
    }
  }

  @override
  Future<void> updateOwner(String userId, Map<String, dynamic> ownerData) async {
    try {
      // Primero obtenemos el documento del owner para tener su ID
      final response = await database.listDocuments(
        databaseId: AppwriteConstants.databaseId,
        collectionId: AppwriteConstants.ownersCollectionId,
        queries: [
          Query.equal('userId', userId),
        ],
      );
      
      if (response.documents.isEmpty) {
        throw Exception('No se encontró el propietario con userId: $userId');
      }
      
      final documentId = response.documents.first.$id;
      
      await database.updateDocument(
        databaseId: AppwriteConstants.databaseId,
        collectionId: AppwriteConstants.ownersCollectionId,
        documentId: documentId,
        data: ownerData,
      );
    } on AppwriteException catch (e) {
      throw Exception(e.message);
    }
  }

  @override
  Future<void> updateCompany(String userId, Map<String, dynamic> companyData) async {
    try {
      // Primero obtenemos el documento de la empresa para tener su ID
      final response = await database.listDocuments(
        databaseId: AppwriteConstants.databaseId,
        collectionId: AppwriteConstants.companiesCollectionId,
        queries: [
          Query.equal('userId', userId),
        ],
      );
      
      if (response.documents.isEmpty) {
        throw Exception('No se encontró la empresa con userId: $userId');
      }
      
      final documentId = response.documents.first.$id;
      
      await database.updateDocument(
        databaseId: AppwriteConstants.databaseId,
        collectionId: AppwriteConstants.companiesCollectionId,
        documentId: documentId,
        data: companyData,
      );
    } on AppwriteException catch (e) {
      throw Exception(e.message);
    }
  }

  @override
  Future<void> updateOperator(String userId, Map<String, dynamic> operatorData) async {
    try {
      // Primero obtenemos el documento del operador para tener su ID
      final response = await database.listDocuments(
        databaseId: AppwriteConstants.databaseId,
        collectionId: AppwriteConstants.operatorsCollectionId,
        queries: [
          Query.equal('userId', userId),
        ],
      );
      
      if (response.documents.isEmpty) {
        throw Exception('No se encontró el operador con userId: $userId');
      }
      
      final documentId = response.documents.first.$id;
      
      await database.updateDocument(
        databaseId: AppwriteConstants.databaseId,
        collectionId: AppwriteConstants.operatorsCollectionId,
        documentId: documentId,
        data: operatorData,
      );
    } on AppwriteException catch (e) {
      throw Exception(e.message);
    }
  }

  @override
  Future<String> addIncident(Incident incident) async {
    try {
      final response = await database.createDocument(
        databaseId: AppwriteConstants.databaseId,
        collectionId: AppwriteConstants.incidentsCollectionId,
        documentId: ID.unique(),
        data: {
          'description': incident.description,
          'state': _mapStateToAppwrite(incident.state),
          'reportDate': incident.reportDate.toIso8601String(),
          'resolveDate': incident.resolveDate?.toIso8601String(),
          'apartmentId': incident.apartmentId,
          'companyId': incident.companyId,
          'operatorId': incident.operatorId,
        }
      );
      return response.$id;
    } on AppwriteException catch (e) {
      throw Exception(e.message);
    }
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

  // Método auxiliar para mapear los valores de Appwrite al enum
  IncidentState _mapStateFromAppwrite(String state) {
    switch (state) {
      case 'todo':
        return IncidentState.todo;
      case 'in_progress':
        return IncidentState.inProgress;
      case 'done':
        return IncidentState.done;
      default:
        return IncidentState.todo;
    }
  }

  @override
  Future<List<Incident>> getIncidentsByApartment(String apartmentId) async {
    try {
      final response = await database.listDocuments(
        databaseId: AppwriteConstants.databaseId,
        collectionId: AppwriteConstants.incidentsCollectionId,
        queries: [
          Query.equal('apartmentId', apartmentId),
        ],
      );
      
      return response.documents.map((doc) {
        return Incident.fromJson({
          'incidentId': doc.$id,
          'description': doc.data['description'] ?? '',
          'state': _mapStateFromAppwrite(doc.data['state'] ?? 'todo'),
          'reportDate': doc.data['reportDate'] ?? DateTime.now().toIso8601String(),
          'resolveDate': doc.data['resolveDate'],
          'apartmentId': doc.data['apartmentId'] ?? '',
          'companyId': doc.data['companyId'] ?? '',
          'operatorId': doc.data['operatorId'] ?? '',
        });
      }).toList();
    } on AppwriteException catch (e) {
      throw Exception(e.message);
    }
  }

  @override
  Future<List<Incident>> getIncidentsByCompany(String companyId) async {
    try {
      final response = await database.listDocuments(
        databaseId: AppwriteConstants.databaseId,
        collectionId: AppwriteConstants.incidentsCollectionId,
        queries: [
          Query.equal('companyId', companyId),
        ],
      );
      
      return response.documents.map((doc) {
        return Incident.fromJson({
          'incidentId': doc.$id,
          'description': doc.data['description'] ?? '',
          'state': _mapStateFromAppwrite(doc.data['state'] ?? 'todo'),
          'reportDate': doc.data['reportDate'] ?? DateTime.now().toIso8601String(),
          'resolveDate': doc.data['resolveDate'],
          'apartmentId': doc.data['apartmentId'] ?? '',
          'companyId': doc.data['companyId'] ?? '',
          'operatorId': doc.data['operatorId'] ?? '',
        });
      }).toList();
    } on AppwriteException catch (e) {
      throw Exception(e.message);
    }
  }

  @override
  Future<List<Incident>> getIncidentsByOperator(String operatorId) async {
    try {
      final response = await database.listDocuments(
        databaseId: AppwriteConstants.databaseId,
        collectionId: AppwriteConstants.incidentsCollectionId,
        queries: [
          Query.equal('operatorId', operatorId),
        ],
      );
      
      return response.documents.map((doc) {
        return Incident.fromJson({
          'incidentId': doc.$id,
          'description': doc.data['description'] ?? '',
          'state': _mapStateFromAppwrite(doc.data['state'] ?? 'todo'),
          'reportDate': doc.data['reportDate'] ?? DateTime.now().toIso8601String(),
          'resolveDate': doc.data['resolveDate'],
          'apartmentId': doc.data['apartmentId'] ?? '',
          'companyId': doc.data['companyId'] ?? '',
          'operatorId': doc.data['operatorId'] ?? '',
        });
      }).toList();
    } on AppwriteException catch (e) {
      throw Exception(e.message);
    }
  }

  @override
  Future<void> updateIncident(String incidentId, Map<String, dynamic> incidentData) async {
    try {
      await database.updateDocument(
        databaseId: AppwriteConstants.databaseId,
        collectionId: AppwriteConstants.incidentsCollectionId,
        documentId: incidentId,
        data: incidentData,
      );
    } on AppwriteException catch (e) {
      throw Exception(e.message);
    }
  }

  @override
  Future<Incident> getIncidentById(String incidentId) async {
    try {
      final response = await database.getDocument(
        databaseId: AppwriteConstants.databaseId,
        collectionId: AppwriteConstants.incidentsCollectionId,
        documentId: incidentId,
      );
      
      return Incident.fromJson({
        'incidentId': response.$id,
        'description': response.data['description'] ?? '',
        'state': _mapStateFromAppwrite(response.data['state'] ?? 'todo'),
        'reportDate': response.data['reportDate'] ?? DateTime.now().toIso8601String(),
        'resolveDate': response.data['resolveDate'],
        'apartmentId': response.data['apartmentId'] ?? '',
        'companyId': response.data['companyId'] ?? '',
        'operatorId': response.data['operatorId'] ?? '',
      });
    } on AppwriteException catch (e) {
      throw Exception(e.message);
    }
  }

  @override
  Future<List<Incident>> getAllIncidents() async {
    try {
      final response = await database.listDocuments(
        databaseId: AppwriteConstants.databaseId,
        collectionId: AppwriteConstants.incidentsCollectionId,
      );
      
      return response.documents.map((doc) {
        return Incident.fromJson({
          'incidentId': doc.$id,
          'description': doc.data['description'] ?? '',
          'state': _mapStateFromAppwrite(doc.data['state'] ?? 'todo'),
          'reportDate': doc.data['reportDate'] ?? DateTime.now().toIso8601String(),
          'resolveDate': doc.data['resolveDate'],
          'apartmentId': doc.data['apartmentId'] ?? '',
          'companyId': doc.data['companyId'] ?? '',
          'operatorId': doc.data['operatorId'] ?? '',
        });
      }).toList();
    } on AppwriteException catch (e) {
      throw Exception(e.message);
    }
  }
}
