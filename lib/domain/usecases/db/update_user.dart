import 'package:realstatemanager/domain/repositories/db_repository.dart';

class UpdateUser {
  final DbRepository repository;

  UpdateUser(this.repository);

  Future<void> call(String userId, Map<String, dynamic> userData) async {
    // Actualizamos la fecha de actualización
    userData['updateDate'] = DateTime.now().toIso8601String();
    
    return await repository.updateUser(userId, userData);
  }
}
