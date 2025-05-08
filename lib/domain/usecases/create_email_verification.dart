import 'package:realstatemanager/domain/repositories/auth_repository.dart';

class CreateEmailVerification {
  final AuthRepository repository;

  CreateEmailVerification(this.repository);

  Future<void> call() {
    return repository.createEmailVerification();
  }
} 