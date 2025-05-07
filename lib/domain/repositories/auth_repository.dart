abstract class AuthRepository {

  Future<String> signup({required String email, required String password, required String userType});
  Future<String> login({required String email, required String password});
  Future<void> logout();
  Future<String> loginWithGoogle();
}
