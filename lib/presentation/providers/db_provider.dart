import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:realstatemanager/data/repositories/db_repository_impl.dart';
import 'package:realstatemanager/confg/appwrite_provider.dart';
import 'package:realstatemanager/domain/usecases/usecases.dart';
import 'package:realstatemanager/domain/models/models.dart';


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