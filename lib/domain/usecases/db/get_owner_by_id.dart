import 'package:realstatemanager/domain/repositories/db_repository.dart';

class GetOwnerById {
  final DbRepository repository;

  GetOwnerById(this.repository);

  Future<Map<String, dynamic>> call(String ownerId) async {
    return await repository.getOwnerById(ownerId);
  }
}