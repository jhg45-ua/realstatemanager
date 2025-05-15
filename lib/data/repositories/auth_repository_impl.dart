import 'package:appwrite/appwrite.dart';
import 'package:appwrite/enums.dart';

import 'package:realstatemanager/domain/repositories/auth_repository.dart';

/// Implementación del repositorio de autenticación usando Appwrite
class AuthRepositoryImpl implements AuthRepository {
  final Account account;

  AuthRepositoryImpl(this.account);

  /// Registra un nuevo usuario con email, contraseña y tipo de usuario
  /// - Utiliza Appwrite para crear la cuenta
  /// - Retorna mensaje de éxito o lanza excepción en caso de error
  @override
  Future<Map<String, String>> signup({
    required String email, 
    required String password, 
    required String userType,
    required String name,
  }) async {
    try {
      final userId = ID.unique();
      final result = await account.create(
        userId: userId, 
        email: email, 
        password: password, 
        name: name
      );
      
      // Crear sesión después de la creación de la cuenta
      await account.createEmailPasswordSession(
        email: email, 
        password: password
      );

      // Enviar correo de verificación
      await account.createVerification(
        url: 'https://fixflats.tech'
      );
      
      return {
        'userId': userId,
        'message': 'Usuario creado con éxito: ${result.email}'
      };
    } on AppwriteException catch (e) {
      throw Exception('Error al crear la cuenta: ${e.message}');
    }
  }

  /// Inicia sesión con email y contraseña
  /// - Verifica si el email está verificado
  /// - Lanza excepción 'show_verification_dialog' si no está verificado
  /// - Retorna ID de sesión o lanza error
  @override
  Future<String> login({required String email, required String password}) async {
    try {
      // Intentar cerrar la sesión actual antes de crear una nueva
      try {
        final session = await account.getSession(sessionId: 'current');
        if (session.userId.isNotEmpty) {
          await account.deleteSession(sessionId: 'current');
        }
      } catch (_) {
        // Ignorar si no hay sesión activa
      }
      final session = await account.createEmailPasswordSession(
        email: email, 
        password: password
      );

      // Obtén los datos del usuario
      final user = await account.get();

      if (!user.emailVerification) {
        // Enviar correo de verificación en lugar de lanzar excepción
        await account.createVerification(
          url: 'https://fixflats.tech'
        );
        throw Exception('email_not_verified');
      }

      return 'Sesion iniciada con exito: ${session.$id}';
    } on AppwriteException catch (e) {
      throw Exception('Error al iniciar sesion: ${e.message}');
    }
  }

  /// Cierra la sesión actual del usuario
  /// - Elimina la sesión activa en Appwrite
  @override
  Future<void> logout() async {
    try {
      final session = await account.getSession(sessionId: 'current');
      if (session.userId.isNotEmpty) {
        await account.deleteSession(sessionId: 'current');
      }
    } on AppwriteException catch (e) {
      throw Exception('Error al cerrar sesión: ${e.message}');
    }
  }

  /// Comprueba si un usuario es nuevo basándose en la fecha de creación de su cuenta
  /// - Utiliza la marca de tiempo proporcionada antes de la autenticación
  /// - Retorna true si el usuario fue creado después de la marca de tiempo menos un minuto
  @override
  Future<bool> isNewUser(String userCreatedAt, DateTime beforeAuthTime) {
    return Future.value(
      DateTime.parse(userCreatedAt).isAfter(beforeAuthTime.subtract(const Duration(minutes: 1)))
    );
  }

  /// Autenticación con Google mediante OAuth2
  /// - Maneja el flujo de redirección de Appwrite
  /// - Verifica que se obtengan los datos del usuario correctamente
  /// - Establece el tipo de usuario como parte del perfil
  /// - Detecta si es un nuevo usuario o uno existente
  @override
  Future<Map<String, dynamic>> loginWithGoogle({required String userType}) async {
    try {
      // Guardar la hora antes de iniciar la autenticación
      final beforeAuth = DateTime.now();
      
      await account.createOAuth2Session(
        provider: OAuthProvider.google,
      );
      
      // Esperar un momento para que se complete la redirección
      await Future.delayed(const Duration(seconds: 2));
      
      // Verificar que la sesión se creó correctamente
      final user = await account.get();
      
      if (user.$id.isEmpty) {
        throw Exception('No se pudo obtener la información del usuario');
      }
      
      // Ahora usamos directamente la función isNewUser
      final isNewUserResult = await isNewUser(user.$createdAt, beforeAuth);
      
      // Si es un nuevo usuario y se proporciona un tipo de usuario, actualizar el perfil
      if (isNewUserResult && userType.isNotEmpty) {
        // Usar el nombre real del usuario de Google
        final username = user.name;
        
        // Actualizar el nombre del usuario con su nombre real
        await account.updateName(name: username);
      }
      
      return {
        'message': 'Sesión iniciada con Google: ${user.email}',
        'isNewUser': isNewUserResult,
      };
    } on AppwriteException catch (e) {
      throw Exception('Error al iniciar sesión con Google: ${e.message}');
    }
  }

  /// Solicita verificación de email
  /// - Envía correo de verificación a la dirección registrada
  /// - Usa URL local para desarrollo (debería cambiarse en producción)
  @override
  Future<void> createEmailVerification() async {
    try {
      await account.createVerification(
        url: 'https://fixflats.tech'
      );
    } on AppwriteException catch (e) {
      throw Exception('Error al crear la verificación de email: ${e.message}');
    }
  }

  /// Confirma la verificación de email
  /// - Valida el código secreto recibido por el usuario
  /// - Actualiza el estado de verificación en Appwrite
  @override
  Future<void> updateEmailVerification({required String userId, required String secret}) async {
    try {
      await account.updateVerification(
        userId: userId,
        secret: secret
      );
    } on AppwriteException catch (e) {
      throw Exception('Error al actualizar la verificación de email: ${e.message}');
    }
  }

  /// Obtiene la información del usuario actualmente autenticado
  /// - Retorna un mapa con los datos del usuario
  /// - Lanza excepción si no hay usuario autenticado
  @override
  Future<Map<String, dynamic>> getCurrentUser() async {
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
      throw Exception('Error al obtener el usuario actual: ${e.message}');
    }
  }
}