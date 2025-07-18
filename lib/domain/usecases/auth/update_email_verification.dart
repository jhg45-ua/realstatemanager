import 'package:realstatemanager/domain/repositories/auth_repository.dart';

// Use case for updating an email verification
// This use case is responsible for updating an email verification in the database
// It takes the user ID and secret as input and returns the updated email verification
class UpdateEmailVerification {
  final AuthRepository repository;

  UpdateEmailVerification(this.repository);

  // Updates an email verification in the database
  // Returns the updated email verification
  Future<void> call({required String userId, required String secret}) {
    return repository.updateEmailVerification(userId: userId, secret: secret);
  }
} 