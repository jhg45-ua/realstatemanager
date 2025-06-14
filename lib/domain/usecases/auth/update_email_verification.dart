import 'package:realstatemanager/domain/repositories/auth_repository.dart';

class UpdateEmailVerification {
  final AuthRepository repository;

  UpdateEmailVerification(this.repository);

  Future<void> call({required String userId, required String secret}) {
    return repository.updateEmailVerification(userId: userId, secret: secret);
  }
} 