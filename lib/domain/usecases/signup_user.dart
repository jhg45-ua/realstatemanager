import 'package:realstatemanager/domain/repositories/auth_repository.dart';

class SignupUser {
  final AuthRepository repository;

  SignupUser(this.repository);

  Future<Map<String, String>> call({
    required String email, 
    required String password, 
    required String userType,
    required String name,
  }) {
    return repository.signup(
      email: email, 
      password: password, 
      userType: userType,
      name: name,
    );
  }
}