import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:realstatemanager/data/repositories/auth_repository_impl.dart';
import 'package:realstatemanager/confg/appwrite_provider.dart';
import 'package:realstatemanager/domain/usecases/usecases.dart';

/// Provider for the authentication repository implementation
/// Creates an instance of AuthRepositoryImpl with Appwrite account dependency
final authRepositoryProvider = Provider<AuthRepositoryImpl>((ref) {
  final account = ref.watch(accountProvider);
  return AuthRepositoryImpl(account);
});

/// Parameters class for signup operations
/// Encapsulates all required data for user registration
class SignupParams {
  final String email;
  final String password;
  final String userType;
  final String name;

  SignupParams({
    required this.email, 
    required this.password, 
    required this.userType,
    required this.name,
  });
}

/// Parameters class for login operations
/// Encapsulates credentials for email/password authentication
class LoginParams {
  final String email;
  final String password;

  LoginParams({required this.email, required this.password});
}

/// Parameters class for email verification update operations
class UpdateEmailVerificationParams {
  final String userId;
  final String secret;

  UpdateEmailVerificationParams({required this.userId, required this.secret});
}

/// Parameters class for checking if a user is new
class IsNewUserParams {
  final String userCreatedAt;
  final DateTime beforeAuthTime;

  IsNewUserParams({required this.userCreatedAt, required this.beforeAuthTime});
}

/// Provider for user signup functionality
/// Returns a map containing user ID and status message
final signupUserProvider = FutureProvider.family<Map<String, String>, SignupParams>((ref, params) async {
  final authRepository = ref.watch(authRepositoryProvider);
  final signupUseUsecase = SignupUser(authRepository);

  final result = await signupUseUsecase.call(
    email: params.email, 
    password: params.password, 
    userType: params.userType,
    name: params.name,
  );
  return result;
});

/// Provider for user login functionality
/// Returns a success message upon successful authentication
final loginUserProvider = FutureProvider.family<String, LoginParams>((ref, params) async {
  final authRepository = ref.watch(authRepositoryProvider);
  final loginUserUsecase = LoginUser(authRepository);

  final result = await loginUserUsecase.call(
    email: params.email, 
    password: params.password
  );
  return result;
});

/// Provider for user logout functionality
/// Handles session cleanup and user sign-out
final logoutUserProvider = FutureProvider<void>((ref) async {
  final authRepository = ref.watch(authRepositoryProvider);
  final logoutUseCase = LogoutUser(authRepository);

  await logoutUseCase.call();
});

/// Provider for Google OAuth login functionality
/// Returns user data and authentication status
final loginWithGoogleProvider = FutureProvider.family<Map<String, dynamic>, String>((ref, userType) async {
  final authRepository = ref.watch(authRepositoryProvider);
  final loginWithGoogleUseCase = LoginWithGoogle(authRepository);

  final result = await loginWithGoogleUseCase.call(userType: userType);
  
  return result;
});

final createEmailVerificationProvider = FutureProvider((ref) async {
  final authRepository = ref.watch(authRepositoryProvider);
  final createEmailVerificationUseCase = CreateEmailVerification(authRepository);

  final result = await createEmailVerificationUseCase.call();

  return result;
});

final updateEmailVerificationProvider = FutureProvider.family<void, UpdateEmailVerificationParams>((ref, params) async {
  final authRepository = ref.watch(authRepositoryProvider);
  final updateEmailVerificationUseCase = UpdateEmailVerification(authRepository);

  final result = await updateEmailVerificationUseCase.call(
    userId: params.userId,
    secret: params.secret
  );

  return result;
});

final getCurrentUserProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final authRepository = ref.watch(authRepositoryProvider);
  final getCurrentUserUseCase = GetCurrentUser(authRepository);

  final result = await getCurrentUserUseCase.call();
  
  return result;
});

final isNewUserProvider = FutureProvider.family<bool, IsNewUserParams>((ref, params) async {
  final authRepository = ref.watch(authRepositoryProvider);
  final isNewUserUseCase = IsNewUser(authRepository);

  final result = await isNewUserUseCase.call(
    userCreatedAt: params.userCreatedAt, 
    beforeAuthTime: params.beforeAuthTime
  );
  
  return result;
});