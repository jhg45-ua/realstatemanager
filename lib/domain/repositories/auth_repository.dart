abstract class AuthRepository {
  Future<Map<String, String>> signup({
    required String email, 
    required String password, 
    required String userType,
    required String name,
  });
  Future<String> login({required String email, required String password});
  Future<void> logout();
  Future<Map<String, dynamic>> loginWithGoogle({required String userType});
  Future<void> createEmailVerification();
  Future<void> updateEmailVerification({required String userId, required String secret});
  Future<Map<String, dynamic>> getCurrentUser();
  Future<bool> isNewUser(String userCreatedAt, DateTime beforeAuthTime);
}
