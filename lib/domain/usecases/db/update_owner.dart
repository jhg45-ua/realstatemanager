import 'package:realstatemanager/domain/repositories/db_repository.dart';

class UpdateOwner {
  final DbRepository repository;

  UpdateOwner(this.repository);

  Future<void> call(String userId, Map<String, dynamic> ownerData) async {
    return await repository.updateOwner(userId, ownerData);
  }
}
