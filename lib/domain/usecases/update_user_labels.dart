import 'package:realstatemanager/domain/repositories/users_repository.dart';

class UpdateUserLabels {
  final UsersRepository repository;

  UpdateUserLabels(this.repository);

  Future<void> call({required String userId, required List<String> labels}) {
    return repository.updateLabels(
      userId: userId, 
      labels: labels
    );
  }
} 