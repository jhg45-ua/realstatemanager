abstract class UsersRepository {
  Future<void> updateLabels({required String userId, required List<String> labels});
  Future<List<String>> getUserLabels(String userId);
} 