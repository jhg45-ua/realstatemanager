// AuthRepository interface for authentication operations
// This interface defines the methods for user authentication and session management
abstract class AuthRepository {
  // Signs up a new user with email and password
  Future<Map<String, String>> signup({
    required String email, 
    required String password, 
    required String userType,
    required String name,
  });

  // Logs in a user with email and password
  Future<String> login({required String email, required String password});

  // Logs out the current user
  Future<void> logout();

  // Logs in a user with Google
  Future<Map<String, dynamic>> loginWithGoogle({required String userType});

  // Creates an email verification
  Future<void> createEmailVerification();

  // Updates an email verification
  Future<void> updateEmailVerification({required String userId, required String secret});

  // Gets the current user
  Future<Map<String, dynamic>> getCurrentUser();

  // Checks if the user is new
  Future<bool> isNewUser(String userCreatedAt, DateTime beforeAuthTime);
}
