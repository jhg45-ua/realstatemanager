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
  Future<Map<String, String>> signup({required String email, required String password, required String userType}) async {
    try {
      final userId = ID.unique();
      final result = await account.create(
        userId: userId, 
        email: email, 
        password: password, 
        name: userType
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

  /// Autenticación con Google mediante OAuth2
  /// - Maneja el flujo de redirección de Appwrite
  /// - Verifica que se obtengan los datos del usuario correctamente
  @override
  Future<String> loginWithGoogle() async {
    try {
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
      
      return 'Sesión iniciada con Google: ${user.email}';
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
}