import 'package:realstatemanager/domain/repositories/auth_repository.dart';

/// Caso de uso para comprobar si un usuario es nuevo
class IsNewUser {
  final AuthRepository repository;

  IsNewUser(this.repository);

  /// Comprueba si un usuario es nuevo basado en su fecha de creación
  /// @param userCreatedAt Fecha de creación del usuario (formato ISO)
  /// @param beforeAuthTime Marca de tiempo antes de la autenticación
  /// @return true si el usuario es nuevo, false en caso contrario
  Future<bool> call({
    required String userCreatedAt,
    required DateTime beforeAuthTime,
  }) async {
    return await repository.isNewUser(userCreatedAt, beforeAuthTime);
  }
} 