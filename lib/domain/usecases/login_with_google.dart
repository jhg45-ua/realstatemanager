import 'package:realstatemanager/domain/repositories/auth_repository.dart';

class LoginWithGoogle {
  final AuthRepository repository;

  LoginWithGoogle(this.repository);

  Future<String> call() {
    return repository.loginWithGoogle();
  }
} 