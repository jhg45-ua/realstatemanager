import 'package:realstatemanager/domain/repositories/db_repository.dart';

class GetCompanyById {
  final DbRepository repository;

  GetCompanyById(this.repository);

  Future<Map<String, dynamic>> call(String userId) async {
    return await repository.getCompanyById(userId);
  }
}