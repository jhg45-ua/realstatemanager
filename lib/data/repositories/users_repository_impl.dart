import 'package:dart_appwrite/dart_appwrite.dart' as server;
import 'package:logging/logging.dart';

import 'package:realstatemanager/confg/logging_config.dart';
import 'package:realstatemanager/domain/repositories/users_repository.dart';

/// Implementación simplificada del repositorio de usuarios con el Server SDK
class UsersRepositoryImpl implements UsersRepository {
  static final Logger _logger = LoggingConfig.getLogger('UsersRepositoryImpl');
  final server.Users users;

  UsersRepositoryImpl(this.users);
  
  // ==================== CORE USER OPERATIONS ====================
  
  /// Ejecuta operaciones de usuario con manejo de errores unificado
  Future<T> _execute<T>(String operation, Future<T> Function() userOperation) async {
    try {
      _logger.info('[USERS] Iniciando operación: $operation');
      final result = await userOperation();
      _logger.info('[USERS] Operación "$operation" completada. Resultado: '
          '${result is Map || result is List ? '' : result.toString()}');
      return result;
    } catch (e, stack) {
      _logger.severe('[USERS] Error en $operation: $e', e, stack);
      throw Exception('Error en $operation: $e');
    }
  }
  
  // ==================== USER OPERATIONS ====================

  @override
  Future<void> updateLabels({required String userId, required List<String> labels}) => 
    _execute('actualizar etiquetas del usuario', () => 
      users.updateLabels(userId: userId, labels: labels));

  @override
  Future<List<String>> getUserLabels(String userId) => 
    _execute('obtener etiquetas del usuario', () async {
      final user = await users.get(userId: userId);
      return user.labels;
    });
} 