abstract class TeamRepository {
  Future<void> addUserToTeam({required String teamId, required String userId, required String email});
} 