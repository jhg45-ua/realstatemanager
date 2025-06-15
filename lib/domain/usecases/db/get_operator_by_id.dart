import 'package:realstatemanager/domain/repositories/db_repository.dart';

class GetOperatorById {
  final DbRepository repository;

  GetOperatorById(this.repository);

  Future<Map<String, dynamic>> call(String userId) async {
    return await repository.getOperatorById(userId);
  }
}