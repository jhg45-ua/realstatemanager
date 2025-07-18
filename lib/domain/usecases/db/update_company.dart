import 'package:realstatemanager/domain/repositories/db_repository.dart';

// Use case for updating a company
// This use case is responsible for updating a company in the database
// It takes the user ID and company data as input and returns the updated company data
class UpdateCompany {
  final DbRepository repository;

  UpdateCompany(this.repository);

  // Updates a company in the database
  // Returns the updated company data
  Future<void> call(String userId, Map<String, dynamic> companyData) async {
    return await repository.updateCompany(userId, companyData);
  }
}
