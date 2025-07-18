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
  
  /// Executes user operations with unified error handling
  Future<T> _execute<T>(String operation, Future<T> Function() userOperation) async {
    try {
      _logger.info('[USERS] Starting operation: $operation');
      final result = await userOperation();
      _logger.info('[USERS] Operation "$operation" completed. Result: '
          '${result is Map || result is List ? '' : result.toString()}');
      return result;
    } catch (e, stack) {
      _logger.severe('[USERS] Error in $operation: $e', e, stack);
      throw Exception('Error in $operation: $e');
    }
  }
  
  // ==================== USER OPERATIONS ====================

  // Updates the labels of a user
  @override
  Future<void> updateLabels({required String userId, required List<String> labels}) => 
    _execute('update user labels', () => 
      users.updateLabels(userId: userId, labels: labels));

  // Gets the labels of a user
  @override
  Future<List<String>> getUserLabels(String userId) => 
    _execute('get user labels', () async {
      final user = await users.get(userId: userId);
      return user.labels;
    });
} 