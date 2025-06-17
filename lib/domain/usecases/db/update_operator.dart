import 'package:realstatemanager/domain/repositories/db_repository.dart';

class UpdateOperator {
  final DbRepository repository;

  UpdateOperator(this.repository);

  Future<void> call(String userId, Map<String, dynamic> operatorData) async {
    return await repository.updateOperator(userId, operatorData);
  }
}
