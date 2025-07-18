import 'package:realstatemanager/domain/repositories/db_repository.dart';

// Use case for getting an operator by its ID
// This use case is responsible for getting an operator from the database
// It takes the operator ID as input and returns the operator data
class GetOperatorById {
  final DbRepository repository;

  GetOperatorById(this.repository);

  // Gets an operator by its ID
  // Returns the operator data
  Future<Map<String, dynamic>> call(String userId) async {
    return await repository.getOperatorById(userId);
  }
}