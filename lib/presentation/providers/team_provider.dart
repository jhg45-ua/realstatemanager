import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:realstatemanager/data/repositories/team_repository_impl.dart';
import 'package:realstatemanager/domain/usecases/usecases.dart';
import 'package:realstatemanager/confg/appwrite_provider.dart';

final teamRepositoryProvider = Provider<TeamRepositoryImpl>((ref) {
  final teams = ref.watch(teamsProvider);
  return TeamRepositoryImpl(teams);
});

class AddUserToTeamParams {
  final String teamId;
  final String userId;
  final String email;

  AddUserToTeamParams({required this.userId, required this.teamId, required this.email});
}

final addUserToTeamProvider = FutureProvider.family<void, AddUserToTeamParams>((ref, params) async {
  final teamRepository = ref.watch(teamRepositoryProvider);
  final addUserToTeamUseCase = AddUserToTeam(teamRepository);
  await addUserToTeamUseCase.call(
    teamId: params.teamId,
    userId: params.userId,
    email: params.email,
  );
}); 