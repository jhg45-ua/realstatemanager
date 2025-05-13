import 'package:realstatemanager/domain/repositories/team_repository.dart';

class AddUserToTeam {
  final TeamRepository repository;

  AddUserToTeam(this.repository);

  Future<void> call({required String teamId, required String userId, required String email}) {
    return repository.addUserToTeam(teamId: teamId, userId: userId, email: email);
  }
} 