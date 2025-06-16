import 'package:realstatemanager/domain/models/models.dart';

abstract class DbRepository {
  Future<String> addUser(User user);
  Future<void> addOwner(Owner owner, String userId);
  Future<void> addMaintenanceCompany(MaintenanceCompany company, String userId);
  Future<void> addOperator(Operator operator, String userId);
  Future<Map<String, dynamic>> getUserById(String userId);
  Future<Map<String, dynamic>> getOwnerById(String ownerId);
  Future<Map<String, dynamic>> getCompanyById(String userId);
  Future<Map<String, dynamic>> getOperatorById(String userId);
}
