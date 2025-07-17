import 'package:appwrite/appwrite.dart';
import 'package:dart_appwrite/dart_appwrite.dart' as server;

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Appwrite constants loaded from environment variables
/// Contains all the collection IDs and team IDs required for the application
class AppwriteConstants {
  static String endpoint = dotenv.env['APPWRITE_ENDPOINT']!;
  static String projectId = dotenv.env['APPWRITE_PROJECT_ID']!;
  static String apiKey = dotenv.env['APPWRITE_API_KEY']!;
  static String databaseId = dotenv.env['DATABASE_ID']!;
  static String usersCollectionId = dotenv.env['USERS_ID']!;
  static String ownersCollectionId = dotenv.env['OWNERS_ID']!;
  static String companiesCollectionId = dotenv.env['COMPANIES_ID']!;
  static String operatorsCollectionId = dotenv.env['OPERATORS_ID']!;
  static String apartmentsCollectionId = dotenv.env['APARTMENTS_ID']!;
  static String incidentsCollectionId = dotenv.env['INCIDENTS_ID']!;
  static String ownersTeamId = dotenv.env['OWNERS_TEAM_ID']!;
  static String companiesTeamId = dotenv.env['COMPANIES_TEAM_ID']!;
  static String operatorsTeamId = dotenv.env['OPERATORS_TEAM_ID']!;
  static String incidentsImagesId = dotenv.env['INCIDENTS_IMAGES']!;
}

// Appwrite Client SDK provider for client-side operations
final appwriteClientProvider = Provider<Client>((ref) {
  return Client()
    .setEndpoint(AppwriteConstants.endpoint)
    .setProject(AppwriteConstants.projectId);
});

// Appwrite Server SDK provider for server-side operations
// Note: This requires server privileges and an API key with appropriate permissions
final appwriteServerProvider = Provider<server.Client>((ref) {
  return server.Client()
    .setEndpoint(AppwriteConstants.endpoint)
    .setProject(AppwriteConstants.projectId)
    .setKey(AppwriteConstants.apiKey);
});

// Appwrite Account provider for authentication operations
final accountProvider = Provider<Account>((ref) {
  final client = ref.watch(appwriteClientProvider);
  return Account(client);
});

// Appwrite Database provider for database operations
final databaseProvider = Provider<Databases>((ref) {
  final client = ref.watch(appwriteClientProvider);
  return Databases(client);
});

// Appwrite Users provider (Server SDK) for user management operations
final usersProvider = Provider<server.Users>((ref) {
  final client = ref.watch(appwriteServerProvider);
  return server.Users(client);
});

// Appwrite Storage provider for file storage operations
final storageProvider = Provider<Storage>((ref) {
  final client = ref.watch(appwriteClientProvider);
  return Storage(client);
});