import 'package:realstatemanager/domain/models/models.dart';
import 'package:realstatemanager/domain/repositories/db_repository.dart';

// Use case for adding a user
// This use case is responsible for adding a user to the database
// It takes the user and company ID as input and returns the user ID
class AddUser {
  final DbRepository repository;

  AddUser(this.repository);

  // Adds a user to the database
  // Returns the user ID
  Future<void> call(User user, {String? companyId}) async {
    // First, add the user to the general users collection and get the userId
    final userId = await repository.addUser(user);

    // Then, based on the user type, add them to their specific collection using the userId
    switch (user.userType) {
      case UserType.owner:
        final owner = Owner(
          ownerId: userId,
          userId: userId,
          address: '', // Default values, can be updated later
          phone: '',
        );
        await repository.addOwner(owner, userId);
        break;
      case UserType.company:
        // Create a new MaintenanceCompany object with the user's data
        final company = MaintenanceCompany(
          companyId: userId, // Use the same ID for the company
          userId: userId,
          companyName: user.name, // Use the user's name as the company name
          address: '', // Default values, can be updated later
          phone: '',
        );
        await repository.addMaintenanceCompany(company, userId);
        break;
      case UserType.operator:
        final operator = Operator(
          operatorId: userId,
          userId: userId,
          companyId: companyId ?? '', // Use empty string if companyId is not provided
          phone: '', // Default value, can be updated later
        );
        await repository.addOperator(operator, userId);
        break;
    }
  }
} 