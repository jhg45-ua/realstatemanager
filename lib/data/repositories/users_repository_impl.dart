import 'package:dart_appwrite/dart_appwrite.dart' as server;
import 'package:realstatemanager/domain/repositories/users_repository.dart';

/// Implementación del repositorio de usuarios con el Server SDK
class UsersRepositoryImpl implements UsersRepository {
  final server.Users users;

  UsersRepositoryImpl(this.users);

  /// Actualiza las etiquetas de un usuario
  /// - Usando el Server SDK podemos actualizar directamente las etiquetas
  @override
  Future<void> updateLabels({required String userId, required List<String> labels}) async {
    try {
      await users.updateLabels(
        userId: userId,
        labels: labels,
      );
    } catch (e) {
      throw Exception('Error al actualizar las etiquetas del usuario: $e');
    }
  }

  /// Obtiene las etiquetas de un usuario
  @override
  Future<List<String>> getUserLabels(String userId) async {
    try {
      final user = await users.get(
        userId: userId,
      );
      return user.labels;
    } catch (e) {
      throw Exception('Error al obtener las etiquetas del usuario: $e');
    }
  }
} 