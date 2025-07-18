import 'package:realstatemanager/domain/repositories/users_repository.dart';

// Use case for updating user labels
// This use case is responsible for updating user labels in the database
// It takes the user ID and labels as input and returns the updated user labels
class UpdateUserLabels {
  final UsersRepository repository;

  UpdateUserLabels(this.repository);

  // Updates user labels in the database
  // Returns the updated user labels
  Future<void> call({required String userId, required List<String> labels}) {
    return repository.updateLabels(
      userId: userId, 
      labels: labels
    );
  }
} 