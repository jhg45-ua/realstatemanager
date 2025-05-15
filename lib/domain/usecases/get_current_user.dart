import 'package:realstatemanager/domain/repositories/auth_repository.dart';

class GetCurrentUser {
  final AuthRepository repository;

  GetCurrentUser(this.repository);

  Future<Map<String, dynamic>> call() {
    return repository.getCurrentUser();
  }
} 