import 'package:appwrite/appwrite.dart';
import 'package:dart_appwrite/dart_appwrite.dart' as server;

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AppwriteConstants {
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
}

// Cliente de Appwrite (Client SDK)
final appwriteClientProvider = Provider<Client>((ref) {
  return Client()
    .setEndpoint(dotenv.env['APPWRITE_ENDPOINT']!)
    .setProject(dotenv.env['APPWRITE_PROJECT_ID']!);
});

// Cliente de Appwrite (Server SDK)
// Nota: Esto requiere privilegios de servidor y una API key con los permisos adecuados
final appwriteServerProvider = Provider<server.Client>((ref) {
  return server.Client()
    .setEndpoint(dotenv.env['APPWRITE_ENDPOINT']!)
    .setProject(dotenv.env['APPWRITE_PROJECT_ID']!)
    .setKey(dotenv.env['APPWRITE_API_KEY']!);
});

// Proveedor de la cuenta de Appwrite
final accountProvider = Provider<Account>((ref) {
  final client = ref.watch(appwriteClientProvider);
  return Account(client);
});

// Proveedor de la base de datos de Appwrite
final databaseProvider = Provider<Databases>((ref) {
  final client = ref.watch(appwriteClientProvider);
  return Databases(client);
});

// Proveedor de Users de Appwrite (Server SDK)
final usersProvider = Provider<server.Users>((ref) {
  final client = ref.watch(appwriteServerProvider);
  return server.Users(client);
});