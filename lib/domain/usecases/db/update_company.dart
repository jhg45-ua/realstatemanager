import 'package:realstatemanager/domain/repositories/db_repository.dart';

class UpdateCompany {
  final DbRepository repository;

  UpdateCompany(this.repository);

  Future<void> call(String userId, Map<String, dynamic> companyData) async {
    return await repository.updateCompany(userId, companyData);
  }
}
