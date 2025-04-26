import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:realstatemanager/domain/usecases/signup_user.dart';
import 'package:realstatemanager/data/repositories/auth_repository_impl.dart';
import 'package:realstatemanager/confg/appwrite_provider.dart';

final authRepositoryProvider = Provider<AuthRepositoryImpl>((ref) {
  final account = ref.watch(accountProvider);
  return AuthRepositoryImpl(account);
});

final signupUserProvider = Provider<SignupUser>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return SignupUser(repository);
});