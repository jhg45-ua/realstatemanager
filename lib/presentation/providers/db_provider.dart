import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:realstatemanager/data/repositories/db_repository_impl.dart';
import 'package:realstatemanager/confg/appwrite_provider.dart';
import 'package:realstatemanager/domain/usecases/usecases.dart';
import 'package:realstatemanager/domain/models/models.dart';


final dbRepositoryProvider = Provider<DbRepositoryImpl>((ref) {
  final databases = ref.watch(databaseProvider);
  return DbRepositoryImpl(databases);
});

final addUserDbProvider = FutureProvider.family<void, User>((ref, user) async {
  final dbRepository = ref.watch(dbRepositoryProvider);
  final addUserUseCase = AddUser(dbRepository);
  await addUserUseCase.call(user);
});