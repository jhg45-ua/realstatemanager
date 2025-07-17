import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:realstatemanager/data/repositories/db_repository_impl.dart';
import 'package:realstatemanager/confg/appwrite_provider.dart';
import 'package:realstatemanager/domain/usecases/usecases.dart';
import 'package:realstatemanager/domain/models/models.dart';
import 'package:realstatemanager/presentation/providers/auth_provider.dart';


final dbRepositoryProvider = Provider<DbRepositoryImpl>((ref) {
  final database = ref.watch(databaseProvider);
  return DbRepositoryImpl(database);
});

final addUserDbProvider = FutureProvider.family<void, User>((ref, user) async {
  final repository = ref.watch(dbRepositoryProvider);
  final addUser = AddUser(repository);
  await addUser(user);
});

class AddUserWithCompanyParams {
  final User user;
  final String? companyId;

  AddUserWithCompanyParams({required this.user, this.companyId});
}

final addUserWithCompanyDbProvider = FutureProvider.family<void, AddUserWithCompanyParams>((ref, params) async {
  final repository = ref.watch(dbRepositoryProvider);
  final addUser = AddUser(repository);
  await addUser(params.user, companyId: params.companyId);
});

final getUserByIdProvider = FutureProvider.family<Map<String, dynamic>, String>((ref, userId) async {
  final repository = ref.watch(dbRepositoryProvider);
  final getUserById = GetUserById(repository);
  return await getUserById(userId);
});

final getOwnerByIdProvider = FutureProvider.family<Map<String, dynamic>, String>((ref, userId) async {
  final repository = ref.watch(dbRepositoryProvider);
  final getOwnerById = GetOwnerById(repository);
  return await getOwnerById(userId);
});

final getCompanyByIdProvider = FutureProvider.family<Map<String, dynamic>, String>((ref, userId) async {
  final repository = ref.watch(dbRepositoryProvider);
  final getCompanyById = GetCompanyById(repository);
  return await getCompanyById(userId);
});

final getOperatorByIdProvider = FutureProvider.family<Map<String, dynamic>, String>((ref, userId) async {
  final repository = ref.watch(dbRepositoryProvider);
  final getOperatorById = GetOperatorById(repository);
  return await getOperatorById(userId);
});

// Providers para actualización
class UpdateUserParams {
  final String userId;
  final Map<String, dynamic> userData;

  UpdateUserParams({required this.userId, required this.userData});
  
  @override
  String toString() => 'UpdateUserParams(userId: $userId, userData: $userData)';
}

final updateUserProvider = FutureProvider.family<void, UpdateUserParams>((ref, params) async {
  final repository = ref.watch(dbRepositoryProvider);
  final updateUser = UpdateUser(repository);
  await updateUser(params.userId, params.userData);
});

class UpdateOwnerParams {
  final String userId;
  final Map<String, dynamic> ownerData;

  UpdateOwnerParams({required this.userId, required this.ownerData});
}

final updateOwnerProvider = FutureProvider.family<void, UpdateOwnerParams>((ref, params) async {
  final repository = ref.watch(dbRepositoryProvider);
  final updateOwner = UpdateOwner(repository);
  await updateOwner(params.userId, params.ownerData);
});

class UpdateCompanyParams {
  final String userId;
  final Map<String, dynamic> companyData;

  UpdateCompanyParams({required this.userId, required this.companyData});
}

final updateCompanyProvider = FutureProvider.family<void, UpdateCompanyParams>((ref, params) async {
  final repository = ref.watch(dbRepositoryProvider);
  final updateCompany = UpdateCompany(repository);
  await updateCompany(params.userId, params.companyData);
});

class UpdateOperatorParams {
  final String userId;
  final Map<String, dynamic> operatorData;

  UpdateOperatorParams({required this.userId, required this.operatorData});
}

final updateOperatorProvider = FutureProvider.family<void, UpdateOperatorParams>((ref, params) async {
  final repository = ref.watch(dbRepositoryProvider);
  final updateOperator = UpdateOperator(repository);
  await updateOperator(params.userId, params.operatorData);
});

// Provider para el caso de uso de crear documento de usuario faltante
final createMissingUserDocumentUseCaseProvider = Provider<CreateMissingUserDocumentUseCase>((ref) {
  final authRepository = ref.watch(authRepositoryProvider);
  final dbRepository = ref.watch(dbRepositoryProvider);
  return CreateMissingUserDocumentUseCase(authRepository, dbRepository);
});