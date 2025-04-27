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
      return 'Usuario creado con éxito: ${result.email}';
    } on AppwriteException catch (e) {
      throw Exception('Error al crear la cuenta: ${e.message}');
    }
  }

  @override
  Future<String> login({required String email, required String password}) async {
    try {
      await account.createEmailPasswordSession(
        email: email, 
        password: password
      );
      return 'Sesion iniciada con exito';
    } on AppwriteException catch (e) {
      throw Exception('Error al iniciar sesion: ${e.message}');
    }
  }
}