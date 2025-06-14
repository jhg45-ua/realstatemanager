import 'package:realstatemanager/domain/models/models.dart';

abstract class DbRepository {
  Future<String> addUser(User user);
  Future<void> addOwner(Owner owner, String userId);
  Future<void> addMaintenanceCompany(Company company, String userId);
  Future<void> addOperator(Operator operator, String userId);
}
