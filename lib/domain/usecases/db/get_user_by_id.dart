import 'package:realstatemanager/domain/repositories/db_repository.dart';

class GetUserById {
  final DbRepository repository;

  GetUserById(this.repository);

  Future<Map<String, dynamic>> call(String userId) async {
    return await repository.getUserById(userId);
  }
}