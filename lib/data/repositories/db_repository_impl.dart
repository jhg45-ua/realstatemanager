import 'package:appwrite/appwrite.dart';

import 'package:realstatemanager/confg/appwrite_provider.dart';
import 'package:realstatemanager/domain/models/models.dart';
import 'package:realstatemanager/domain/repositories/db_repository.dart';

class DbRepositoryImpl extends DbRepository {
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
      
      print('DEBUG - Actualizando documento con ID: $userId');
      print('DEBUG - Datos a actualizar: $userData');
      print('DEBUG - Colección: ${AppwriteConstants.usersCollectionId}');
      print('DEBUG - Base de datos: ${AppwriteConstants.databaseId}');
      
      final response = await database.updateDocument(
        databaseId: AppwriteConstants.databaseId,
        collectionId: AppwriteConstants.usersCollectionId,
        documentId: userId,
        data: userData,
      );
      
      print('DEBUG - Respuesta de actualización: ${response.data}');
      
    } on AppwriteException catch (e) {
      print('DEBUG - Error de Appwrite: ${e.message}');
      print('DEBUG - Código de error: ${e.code}');
      print('DEBUG - Tipo de error: ${e.type}');
      throw Exception('Error de Appwrite: ${e.message}');
    } catch (e) {
      print('DEBUG - Error general: $e');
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
}
