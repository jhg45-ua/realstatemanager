import 'package:appwrite/appwrite.dart';
import 'package:appwrite/enums.dart';
import 'package:logging/logging.dart';

import 'package:realstatemanager/confg/logging_config.dart';
import 'package:realstatemanager/domain/repositories/auth_repository.dart';

// Simplified implementation of the authentication repository using Appwrite
class AuthRepositoryImpl implements AuthRepository {
  static final Logger _logger = LoggingConfig.getLogger('AuthRepositoryImpl');
  final Account account;

  AuthRepositoryImpl(this.account);
  
  // ==================== CORE AUTH OPERATIONS ====================
  
  // Executes authentication operations with unified error handling
  Future<T> _execute<T>(String operation, Future<T> Function() authOperation) async {
    try {
      _logger.info('[AUTH] Starting operation: $operation');
      final result = await authOperation();
      _logger.info('[AUTH] Operation "$operation" completed. Result: '
          '${result is Map || result is List ? '' : result.toString()}');
      return result;
    } catch (e, stack) {
      final errorMsg = e is AppwriteException ? e.message : e.toString();
      _logger.severe('[AUTH] Error in $operation: $errorMsg', e, stack);
      throw Exception('Error in $operation: $errorMsg');
    }
  }
  
  // Creates a session and handles email verification
  Future<String> _createSessionWithVerification(String email, String password) async {
    await _cleanupExistingSession();
    final session = await account.createEmailPasswordSession(email: email, password: password);
    final user = await account.get();
    if (!user.emailVerification) {
      await account.createVerification(url: 'https://fixflats.appwrite.network');
      throw Exception('email_not_verified');
    }
    return 'Session started successfully: ${session.$id}';
  }
  
  // Cleans up existing sessions before creating a new one
  Future<void> _cleanupExistingSession() async {
    try {
      final session = await account.getSession(sessionId: 'current');
      if (session.userId.isNotEmpty) {
        await account.deleteSession(sessionId: 'current');
      }
    } catch (_) {
      // Ignore if there is no active session
    }
  }
  
  // Creates a user and session in one operation
  Future<Map<String, String>> _createUserAndSession(String email, String password, String name) async {
    final userId = ID.unique();
    final result = await account.create(userId: userId, email: email, password: password, name: name);
    await account.createEmailPasswordSession(email: email, password: password);
    await account.createVerification(url: 'https://fixflats.appwrite.network');
    return {
      'userId': userId,
      'message': 'User created successfully: ${result.email}'
    };
  }
  
  // ==================== AUTH OPERATIONS ====================

  @override
  Future<Map<String, String>> signup({
    required String email, 
    required String password, 
    required String userType,
    required String name,
  }) => _execute('create account', () => _createUserAndSession(email, password, name));

  @override
  Future<String> login({required String email, required String password}) => 
    _execute('login', () => _createSessionWithVerification(email, password));

  @override
  Future<void> logout() => _execute('logout', () async {
    _logger.info('=== LOGOUT PROCESS STARTED ===');
    
    bool sessionDeleted = false;
    
    try {
      // 1. Try to delete the current session
      _logger.info('Attempting to delete current session...');
      await account.deleteSession(sessionId: 'current');
      sessionDeleted = true;
      _logger.info('Current session deleted successfully');
    } catch (e) {
      _logger.warning('Failed to delete current session: $e');
      
      // 2. If it fails, try to delete all sessions
      try {
        _logger.info('Attempting to delete all sessions...');
        await account.deleteSessions();
        sessionDeleted = true;
        _logger.info('All sessions deleted successfully');
      } catch (e2) {
        _logger.warning('Failed to delete all sessions: $e2');
        
        // 3. As a last resort, check if there are active sessions
        try {
          _logger.info('Checking for active sessions...');
          final sessions = await account.listSessions();
          if (sessions.sessions.isEmpty) {
            _logger.info('No active sessions found - logout considered successful');
            sessionDeleted = true;
          } else {
            _logger.warning('Active sessions still exist: ${sessions.sessions.length}');
            // Try to delete each session individually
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
          // Assume there are no sessions if we can't list them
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
    _execute('login with Google', () async {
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
  Future<void> createEmailVerification() => _execute('create email verification', () => 
    account.createVerification(url: 'https://fixflats.appwrite.network'));

  @override
  Future<void> updateEmailVerification({required String userId, required String secret}) => 
    _execute('update email verification', () => 
      account.updateVerification(userId: userId, secret: secret));

  @override
  Future<Map<String, dynamic>> getCurrentUser() => _execute('get current user', () async {
    try {
      final user = await account.get();
      return {
        'id': user.$id,
        'name': user.name,
        'email': user.email,
        'emailVerification': user.emailVerification,
        'createdAt': user.$createdAt,
      };
    } on AppwriteException catch (e) {
      if (e.code == 401 || (e.message?.contains('missing scope') ?? false)) {
        // User not authenticated, return empty map
        return {};
      }
      rethrow;
    }
  });

  // Checks if the current session is valid
  Future<bool> isSessionValid() async {
    try {
      await account.get();
      return true;
    } catch (e) {
      return false;
    }
  }
}