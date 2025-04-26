import 'package:appwrite/appwrite.dart';

import 'package:realstatemanager/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final Account account;

  AuthRepositoryImpl(this.account);

  @override
  Future<void> signup({required String email, required String password, required String userType}) async {
    await account.create(
      userId: ID.unique(), 
      email: email, 
      password: password, 
      name: userType
    );
  }
}