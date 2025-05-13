abstract class AuthRepository {
  Future<Map<String, String>> signup({required String email, required String password, required String userType});
  Future<String> login({required String email, required String password});
  Future<void> logout();
  Future<String> loginWithGoogle();
  Future<void> createEmailVerification();
  Future<void> updateEmailVerification({required String userId, required String secret});
}
