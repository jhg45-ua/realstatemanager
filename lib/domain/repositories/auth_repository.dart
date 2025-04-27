abstract class AuthRepository {

  Future<void> signup({required String email, required String password, required String userType});
  Future<void> login({required String email, required String password});
  
}
