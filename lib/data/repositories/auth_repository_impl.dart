import 'package:appwrite/appwrite.dart';
import 'package:appwrite/enums.dart';
import 'package:flutter/material.dart';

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
        // En lugar de cerrar la sesión, lanzamos la excepción para mostrar el diálogo
        throw Exception('show_verification_dialog');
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

  @override
  Future<void> createEmailVerification() async {
    try {
      await account.createVerification(
        url: 'http://localhost:5500/index.html'
      );
    } on AppwriteException catch (e) {
      throw Exception('Error al crear la verificación de email: ${e.message}');
    }
  }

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