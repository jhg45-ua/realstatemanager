import 'package:realstatemanager/domain/models/models.dart';
import 'package:realstatemanager/domain/repositories/db_repository.dart';

class AddUser {
  final DbRepository repository;

  AddUser(this.repository);

  Future<void> call(User user, {String? companyId}) async {
    // Primero añadimos el usuario a la colección general de usuarios y obtenemos el userId
    final userId = await repository.addUser(user);

    // Luego, según el tipo de usuario, lo añadimos a su colección específica usando el userId
    switch (user.userType) {
      case UserType.owner:
        await repository.addOwner(user as Owner, userId);
        break;
      case UserType.company:
        // Crear un nuevo objeto Company con los datos del usuario
        final company = Company(
          userId: userId,
          companyId: userId, // Usamos el mismo ID para la compañía
          companyName: user.name, // Usamos el nombre del usuario como nombre de la compañía
        );
        await repository.addMaintenanceCompany(company, userId);
        break;
      case UserType.operator:
        final operator = Operator(
          userId: userId,
          companyId: companyId ?? '', // Usar cadena vacía si no se proporciona companyId
          phone: '',
        );
        await repository.addOperator(operator, userId);
        break;
    }
  }
} 