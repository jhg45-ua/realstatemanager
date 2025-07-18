import 'package:realstatemanager/domain/repositories/db_repository.dart';

// Use case for updating an operator
// This use case is responsible for updating an operator in the database
// It takes the user ID and operator data as input and returns the updated operator data
class UpdateOperator {
  final DbRepository repository;

  UpdateOperator(this.repository);

  // Updates an operator in the database
  // Returns the updated operator data
  Future<void> call(String userId, Map<String, dynamic> operatorData) async {
    return await repository.updateOperator(userId, operatorData);
  }
}
