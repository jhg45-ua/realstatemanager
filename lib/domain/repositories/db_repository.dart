import 'package:realstatemanager/domain/models/models.dart';

abstract class DbRepository {
  Future<String> addUser(User user);
  Future<void> addOwner(User user, String userId);
  Future<void> addMaintenanceCompany(User user, String userId);
  Future<void> addOperator(User user, String userId);
}
