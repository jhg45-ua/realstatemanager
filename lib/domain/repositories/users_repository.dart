// UsersRepository interface for managing user data
// This interface defines the methods for user data operations
abstract class UsersRepository {
  // Updates the labels of a user
  Future<void> updateLabels({required String userId, required List<String> labels});

  // Gets the labels of a user
  Future<List<String>> getUserLabels(String userId);
} 