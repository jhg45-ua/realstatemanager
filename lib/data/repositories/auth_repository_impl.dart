import 'package:appwrite/appwrite.dart';

import 'package:realstatemanager/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final Account account;

  AuthRepositoryImpl(this.account);

  @override
  Future<String> signup({required String email, required String password, required String userType}) async {
    try {
      final result = await account.create(
        userId: ID.unique(), 
        email: email, 
        password: password, 
        name: userType
      );

      // await account.createVerification(
      //   url: 'http://localhost' // NO se usará, solo para que envíe el email
      // );
      
      return 'Usuario creado con éxito: ${result.email}';
    } on AppwriteException catch (e) {
      throw Exception('Error al crear la cuenta: ${e.message}');
    }
  }

  @override
  Future<String> login({required String email, required String password}) async {
    try {
      final session = await account.createEmailPasswordSession(
        email: email, 
        password: password
      );

      // Obtén los datos del usuario
      final user = await account.get();

      if (!user.emailVerification) {
        // Si no está verificado, cierra sesión inmediatamente
        await account.deleteSession(sessionId: 'current');
        throw Exception('Debes verificar tu correo antes de iniciar sesión.');
      }

      return 'Sesion iniciada con exito: ${session.$id}';
    } on AppwriteException catch (e) {
      throw Exception('Error al iniciar sesion: ${e.message}');
    }
  }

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
}