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
        final owner = Owner(
          ownerId: userId,
          userId: userId,
          address: '', // Valores por defecto, se pueden actualizar después
          phone: '',
        );
        await repository.addOwner(owner, userId);
        break;
      case UserType.company:
        // Crear un nuevo objeto MaintenanceCompany con los datos del usuario
        final company = MaintenanceCompany(
          companyId: userId, // Usamos el mismo ID para la compañía
          userId: userId,
          companyName: user.name, // Usamos el nombre del usuario como nombre de la compañía
          address: '', // Valores por defecto, se pueden actualizar después
          phone: '',
        );
        await repository.addMaintenanceCompany(company, userId);
        break;
      case UserType.operator:
        final operator = Operator(
          operatorId: userId,
          userId: userId,
          companyId: companyId ?? '', // Usar cadena vacía si no se proporciona companyId
          phone: '', // Valor por defecto, se puede actualizar después
        );
        await repository.addOperator(operator, userId);
        break;
    }
  }
} 