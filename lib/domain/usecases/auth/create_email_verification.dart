import 'package:realstatemanager/domain/repositories/auth_repository.dart';

// Use case for creating an email verification
// This use case is responsible for creating an email verification in the database
// It takes the email as input and returns the unique ID of the created email verification
class CreateEmailVerification {
  final AuthRepository repository;

  CreateEmailVerification(this.repository);

  // Creates an email verification in the database
  // Returns the unique ID of the created email verification
  Future<void> call() {
    return repository.createEmailVerification();
  }
} 