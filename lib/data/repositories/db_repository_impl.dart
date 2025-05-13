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
        documentId: user.userId ?? ID.unique(),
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
  Future<void> addOwner(User user, String userId) async {
    try {
      await database.createDocument(
        databaseId: AppwriteConstants.databaseId,
        collectionId: AppwriteConstants.ownersCollectionId,
        documentId: ID.unique(),
        data: {
          'address': '',
          'phone': '',
          'userId': userId,
        }
      );
    } on AppwriteException catch (e) {
      throw Exception(e.message);
    }
  }

  @override
  Future<void> addMaintenanceCompany(User user, String userId) async {
    try {
      await database.createDocument(
        databaseId: AppwriteConstants.databaseId,
        collectionId: AppwriteConstants.companiesCollectionId,
        documentId: ID.unique(),
        data: {
          'companyName': user.name,
          'address': '',
          'phone': '',
          'userId': userId,
        }
      );
    } on AppwriteException catch (e) {
      throw Exception(e.message);
    }
  }

  @override
  Future<void> addOperator(User user, String userId) async {
    try {
      await database.createDocument(
        databaseId: AppwriteConstants.databaseId,
        collectionId: AppwriteConstants.operatorsCollectionId,
        documentId: ID.unique(),
        data: {
          'name': user.name,
          'phone': '',
          'userId': userId,
          'companyId': '',
        }
      );
    } on AppwriteException catch (e) {
      throw Exception(e.message);
    }
  }
}
