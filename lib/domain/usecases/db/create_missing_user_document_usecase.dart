import 'package:realstatemanager/domain/models/models.dart';
import 'package:realstatemanager/domain/repositories/auth_repository.dart';
import 'package:realstatemanager/domain/repositories/db_repository.dart';

// Use case for creating a missing user document in the database
// This can happen if the registration process is interrupted
class CreateMissingUserDocumentUseCase {
  final AuthRepository authRepository;
  final DbRepository dbRepository;

  CreateMissingUserDocumentUseCase(this.authRepository, this.dbRepository);

  // Creates the user document in the database if it doesn't exist
  // Uses the authenticated user's information from Appwrite Auth
  Future<void> call({
    required String userId,
    required UserType userType,
  }) async {
    // Get user information from Appwrite Auth
    final userData = await authRepository.getCurrentUser();
    
    // Create the user in the database
    final newUser = User(
      userId: userId,
      name: userData['name'] ?? 'Usuario',
      email: userData['email'] ?? 'email@example.com',
      password: '',
      userType: userType,
      creationDate: DateTime.parse(userData['createdAt'] ?? DateTime.now().toIso8601String()),
      updateDate: DateTime.now(),
    );

    // First, add the user to the general users collection
    await dbRepository.addUser(newUser);

    // Then, based on the user type, add them to their specific collection
    switch (userType) {
      case UserType.owner:
        final owner = Owner(
          ownerId: userId,
          userId: userId,
          address: '',
          phone: '',
        );
        await dbRepository.addOwner(owner, userId);
        break;
      case UserType.company:
        final company = MaintenanceCompany(
          companyId: userId,
          userId: userId,
          companyName: userData['name'] ?? 'Empresa',
          address: '',
          phone: '',
        );
        await dbRepository.addMaintenanceCompany(company, userId);
        break;
      case UserType.operator:
        final operator = Operator(
          operatorId: userId,
          userId: userId,
          companyId: '',
          phone: '',
        );
        await dbRepository.addOperator(operator, userId);
        break;
    }
  }
}
