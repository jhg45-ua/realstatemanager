import 'package:appwrite/appwrite.dart';
import 'package:realstatemanager/domain/repositories/team_repository.dart';

class TeamRepositoryImpl implements TeamRepository {
  final Teams teams;

  TeamRepositoryImpl(this.teams);

  @override
  Future<void> addUserToTeam({required String teamId, required String userId, required String email}) async {
    await teams.createMembership(
      teamId: teamId,
      email: email,
      roles: ["member"],
      url: 'https://fixflats.tech',
    );
  }
} 