import 'package:realstatemanager/domain/models/models.dart';
import 'package:realstatemanager/domain/repositories/auth_repository.dart';
import 'package:realstatemanager/domain/repositories/db_repository.dart';

/// Use case para crear un documento de usuario faltante en la base de datos
/// Esto puede suceder si el proceso de registro se interrumpe
class CreateMissingUserDocumentUseCase {
  final AuthRepository authRepository;
  final DbRepository dbRepository;

  CreateMissingUserDocumentUseCase(this.authRepository, this.dbRepository);

  /// Crea el documento de usuario en la base de datos si no existe
  /// Utiliza la información del usuario autenticado en Appwrite Auth
  Future<void> call({
    required String userId,
    required UserType userType,
  }) async {
    // Obtener información del usuario desde Appwrite Auth
    final userData = await authRepository.getCurrentUser();
    
    // Crear el usuario en la base de datos
    final newUser = User(
      userId: userId,
      name: userData['name'] ?? 'Usuario',
      email: userData['email'] ?? 'email@example.com',
      password: '',
      userType: userType,
      creationDate: DateTime.parse(userData['createdAt'] ?? DateTime.now().toIso8601String()),
      updateDate: DateTime.now(),
    );

    // Primero añadir el usuario a la colección general
    await dbRepository.addUser(newUser);

    // Luego, según el tipo de usuario, añadirlo a su colección específica
    switch (userType) {
      case UserType.owner:
        final owner = Owner(
          ownerId: userId,
          userId: userId,
          address: '',
          phone: '',
        );
        await dbRepository.addOwner(owner, userId);
        break;
      case UserType.company:
        final company = MaintenanceCompany(
          companyId: userId,
          userId: userId,
          companyName: userData['name'] ?? 'Empresa',
          address: '',
          phone: '',
        );
        await dbRepository.addMaintenanceCompany(company, userId);
        break;
      case UserType.operator:
        final operator = Operator(
          operatorId: userId,
          userId: userId,
          companyId: '',
          phone: '',
        );
        await dbRepository.addOperator(operator, userId);
        break;
    }
  }
}
