import 'package:appwrite/appwrite.dart';
import 'package:appwrite/enums.dart';
import 'package:logging/logging.dart';

import 'package:realstatemanager/confg/logging_config.dart';
import 'package:realstatemanager/domain/repositories/auth_repository.dart';

/// Implementación simplificada del repositorio de autenticación usando Appwrite
class AuthRepositoryImpl implements AuthRepository {
  static final Logger _logger = LoggingConfig.getLogger('AuthRepositoryImpl');
  final Account account;

  AuthRepositoryImpl(this.account);
  
  // ==================== CORE AUTH OPERATIONS ====================
  
  /// Ejecuta operaciones de autenticación con manejo de errores unificado
  Future<T> _execute<T>(String operation, Future<T> Function() authOperation) async {
    try {
      _logger.info('[AUTH] Iniciando operación: $operation');
      final result = await authOperation();
      _logger.info('[AUTH] Operación "$operation" completada. Resultado: '
          '${result is Map || result is List ? '' : result.toString()}');
      return result;
    } catch (e, stack) {
      final errorMsg = e is AppwriteException ? e.message : e.toString();
      _logger.severe('[AUTH] Error en $operation: $errorMsg', e, stack);
      throw Exception('Error en $operation: $errorMsg');
    }
  }
  
  /// Crea una sesión y maneja verificación de email
  Future<String> _createSessionWithVerification(String email, String password) async {
    await _cleanupExistingSession();
    
    final session = await account.createEmailPasswordSession(email: email, password: password);
    final user = await account.get();

    if (!user.emailVerification) {
      await account.createVerification(url: 'https://fixflats.tech');
      throw Exception('email_not_verified');
    }

    return 'Sesión iniciada con éxito: ${session.$id}';
  }
  
  /// Limpia sesiones existentes antes de crear una nueva
  Future<void> _cleanupExistingSession() async {
    try {
      final session = await account.getSession(sessionId: 'current');
      if (session.userId.isNotEmpty) {
        await account.deleteSession(sessionId: 'current');
      }
    } catch (_) {
      // Ignorar si no hay sesión activa
    }
  }
  
  /// Crea usuario y sesión en una operación
  Future<Map<String, String>> _createUserAndSession(String email, String password, String name) async {
    final userId = ID.unique();
    final result = await account.create(userId: userId, email: email, password: password, name: name);
    
    await account.createEmailPasswordSession(email: email, password: password);
    await account.createVerification(url: 'https://fixflats.tech');
    
    return {
      'userId': userId,
      'message': 'Usuario creado con éxito: ${result.email}'
    };
  }
  
  // ==================== AUTH OPERATIONS ====================

  @override
  Future<Map<String, String>> signup({
    required String email, 
    required String password, 
    required String userType,
    required String name,
  }) => _execute('crear cuenta', () => _createUserAndSession(email, password, name));

  @override
  Future<String> login({required String email, required String password}) => 
    _execute('iniciar sesión', () => _createSessionWithVerification(email, password));

  @override
  Future<void> logout() => _execute('cerrar sesión', () async {
    _logger.info('=== LOGOUT PROCESS STARTED ===');
    
    bool sessionDeleted = false;
    
    try {
      // 1. Intentar eliminar la sesión actual
      _logger.info('Attempting to delete current session...');
      await account.deleteSession(sessionId: 'current');
      sessionDeleted = true;
      _logger.info('Current session deleted successfully');
    } catch (e) {
      _logger.warning('Failed to delete current session: $e');
      
      // 2. Si falla, intentar eliminar todas las sesiones
      try {
        _logger.info('Attempting to delete all sessions...');
        await account.deleteSessions();
        sessionDeleted = true;
        _logger.info('All sessions deleted successfully');
      } catch (e2) {
        _logger.warning('Failed to delete all sessions: $e2');
        
        // 3. Como último recurso, verificar si hay sesiones activas
        try {
          _logger.info('Checking for active sessions...');
          final sessions = await account.listSessions();
          if (sessions.sessions.isEmpty) {
            _logger.info('No active sessions found - logout considered successful');
            sessionDeleted = true;
          } else {
            _logger.warning('Active sessions still exist: ${sessions.sessions.length}');
            // Intentar eliminar cada sesión individualmente
            for (final session in sessions.sessions) {
              try {
                await account.deleteSession(sessionId: session.$id);
                _logger.info('Deleted session: ${session.$id}');
              } catch (e3) {
                _logger.warning('Failed to delete session ${session.$id}: $e3');
              }
            }
            sessionDeleted = true;
          }
        } catch (e3) {
          _logger.warning('Failed to list sessions: $e3');
          // Asumir que no hay sesiones si no podemos listarlas
          sessionDeleted = true;
        }
      }
    }
    
    if (sessionDeleted) {
      _logger.info('=== LOGOUT PROCESS COMPLETED SUCCESSFULLY ===');
    } else {
      _logger.warning('=== LOGOUT PROCESS COMPLETED WITH WARNINGS ===');
    }
  });

  @override
  Future<bool> isNewUser(String userCreatedAt, DateTime beforeAuthTime) =>
    Future.value(DateTime.parse(userCreatedAt).isAfter(beforeAuthTime.subtract(const Duration(minutes: 1))));

  @override
  Future<Map<String, dynamic>> loginWithGoogle({required String userType}) => 
    _execute('iniciar sesión con Google', () async {
      final beforeAuth = DateTime.now();
      
      await account.createOAuth2Session(provider: OAuthProvider.google);
      await Future.delayed(const Duration(seconds: 2));
      
      final user = await account.get();
      if (user.$id.isEmpty) throw Exception('No se pudo obtener la información del usuario');
      
      final isNewUserResult = await isNewUser(user.$createdAt, beforeAuth);
      
      if (isNewUserResult && userType.isNotEmpty) {
        await account.updateName(name: user.name);
      }
      
      return {
        'message': 'Sesión iniciada con Google: ${user.email}',
        'isNewUser': isNewUserResult,
      };
    });

  @override
  Future<void> createEmailVerification() => 
    _execute('crear verificación de email', () => 
      account.createVerification(url: 'https://fixflats.tech'));

  @override
  Future<void> updateEmailVerification({required String userId, required String secret}) => 
    _execute('actualizar verificación de email', () => 
      account.updateVerification(userId: userId, secret: secret));

  @override
  Future<Map<String, dynamic>> getCurrentUser() => _execute('obtener usuario actual', () async {
    final user = await account.get();
    return {
      'id': user.$id,
      'name': user.name,
      'email': user.email,
      'emailVerification': user.emailVerification,
      'createdAt': user.$createdAt,
    };
  });

  /// Verifica si la sesión actual es válida
  Future<bool> isSessionValid() async {
    try {
      await account.get();
      return true;
    } catch (e) {
      return false;
    }
  }
}