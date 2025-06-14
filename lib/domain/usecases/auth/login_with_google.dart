import 'package:realstatemanager/domain/repositories/auth_repository.dart';

class LoginWithGoogle {
  final AuthRepository repository;

  LoginWithGoogle(this.repository);

  Future<Map<String, dynamic>> call({required String userType}) {
    return repository.loginWithGoogle(userType: userType);
  }
} 