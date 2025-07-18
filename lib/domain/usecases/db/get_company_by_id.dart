import 'package:realstatemanager/domain/repositories/db_repository.dart';

// Use case for getting a company by its ID
// This use case is responsible for getting a company from the database
// It takes the company ID as input and returns the company data
class GetCompanyById {
  final DbRepository repository;

  GetCompanyById(this.repository);

  // Gets a company by its ID
  // Returns the company data
  Future<Map<String, dynamic>> call(String userId) async {
    return await repository.getCompanyById(userId);
  }
}