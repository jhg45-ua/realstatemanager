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
      return await authOperation();
    } catch (e) {
      final errorMsg = e is AppwriteException ? e.message : e.toString();
      _logger.warning('Error en $operation: $errorMsg');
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
    final session = await account.getSession(sessionId: 'current');
    if (session.userId.isNotEmpty) {
      await account.deleteSession(sessionId: 'current');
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
}