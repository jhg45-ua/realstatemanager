import 'package:realstatemanager/domain/models/user.dart';
import 'package:realstatemanager/domain/repositories/db_repository.dart';

class AddUser {
  final DbRepository repository;

  AddUser(this.repository);

  Future<void> call(User user) async {
    // Primero añadimos el usuario a la colección general de usuarios y obtenemos el userId
    final userId = await repository.addUser(user);

    // Luego, según el tipo de usuario, lo añadimos a su colección específica usando el userId
    switch (user.userType) {
      case UserType.owner:
        await repository.addOwner(user, userId);
        break;
      case UserType.company:
        await repository.addMaintenanceCompany(user, userId);
        break;
      case UserType.operator:
        await repository.addOperator(user, userId);
        break;
    }
  }
} 