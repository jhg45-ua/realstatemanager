import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:realstatemanager/data/repositories/users_repository_impl.dart';
import 'package:realstatemanager/confg/appwrite_provider.dart';
import 'package:realstatemanager/domain/usecases/usecases.dart';

// Provider para el repositorio de usuarios (usa Server SDK)
final usersRepositoryProvider = Provider<UsersRepositoryImpl>((ref) {
  final users = ref.watch(usersProvider);
  return UsersRepositoryImpl(users);
});

// Provider para el caso de uso updateUserLabels
class UpdateUserLabelsParams {
  final String userId;
  final List<String> labels;

  UpdateUserLabelsParams({required this.userId, required this.labels});
}

final updateUserLabelsProvider = FutureProvider.family<void, UpdateUserLabelsParams>((ref, params) async {
  final usersRepository = ref.watch(usersRepositoryProvider);
  final updateUserLabelsUsecase = UpdateUserLabels(usersRepository);

  await updateUserLabelsUsecase.call(
    userId: params.userId, 
    labels: params.labels
  );
});