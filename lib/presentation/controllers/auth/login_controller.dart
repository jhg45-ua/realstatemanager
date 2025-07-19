import 'logging_config_auth_controllers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:realstatemanager/domain/models/models.dart';
import 'package:realstatemanager/presentation/providers/providers.dart';
import 'package:flutter/material.dart';

// Possible states for the login process
enum LoginState { initial, loading, success, error }

// Provider for the login controller
final loginControllerProvider = StateNotifierProvider<LoginController, LoginControllerState>((ref) {
  return LoginController(ref);
});

// State class for the login controller
// Manages the current state, error messages, and selected user type
class LoginControllerState {
  final LoginState state;
  final String? errorMessage;
  final UserType? selectedUserType;

  LoginControllerState({
    this.state = LoginState.initial,
    this.errorMessage,
    this.selectedUserType,
  });

  // Creates a copy of the current state with updated values
  LoginControllerState copyWith({
    LoginState? state,
    String? errorMessage,
    UserType? selectedUserType,
    bool clearError = false,
    bool clearSelectedUserType = false,
  }) {
    return LoginControllerState(
      state: state ?? this.state,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      selectedUserType: clearSelectedUserType ? null : selectedUserType ?? this.selectedUserType,
    );
  }
}

// Login controller that manages authentication state and operations
class LoginController extends StateNotifier<LoginControllerState> {
  final Ref _ref;

  LoginController(this._ref) : super(LoginControllerState());

  // Handles user type selection change (for Google login)
  // Toggles selection if same type is selected again
  void onUserTypeChanged(UserType value) {
    final currentSelected = state.selectedUserType;
    if (currentSelected == value) {
      state = state.copyWith(clearSelectedUserType: true);
    } else {
      state = state.copyWith(selectedUserType: value);
    }
  }

  // Handles email and password login process
  // Returns true if login is successful, false otherwise
  Future<bool> handleEmailLogin({required String email, required String password}) async {
    if (email.isEmpty || password.isEmpty) {
      loginLogger.warning('Attempt to login with empty fields. Email: $email');
      state = state.copyWith(state: LoginState.error, errorMessage: 'Please fill in all fields');
      return false;
    }

    loginLogger.info('Starting login with email: $email');
    state = state.copyWith(state: LoginState.loading, clearError: true);

    try {
      final params = LoginParams(email: email, password: password);
      await _ref.read(loginUserProvider(params).future);
      loginLogger.info('Login successful for $email');
      // Use centralized cleanup service after successful login
      _ref.read(stateCleanupServiceProvider).cleanupAfterLogin(reason: 'email login');
      // Log extra to see the user authenticated after login
      final user = await _ref.read(getCurrentUserProvider.future);
      loginLogger.info('Usuario tras login: $user');
      state = state.copyWith(state: LoginState.success, clearError: true);
      return true;
    } catch (error, stack) {
      loginLogger.severe('Login error for $email: $error', error, stack);
      state = state.copyWith(state: LoginState.error, errorMessage: error.toString());
      return false;
    }
  }

  // Try to get the user several times after Google login
  Future<Map<String, dynamic>> getUserWithRetry(Ref ref, {int retries = 5, Duration delay = const Duration(seconds: 1)}) async {
    for (int i = 0; i < retries; i++) {
      final userData = await ref.read(getCurrentUserProvider.future);
      if (userData['id'] != null && userData['id'].toString().isNotEmpty) {
        return userData;
      }
      await Future.delayed(delay);
    }
    return {};
  }

  // Handles Google login process including new user flow
  // Manages the complete flow including user type selection for new users
  Future<bool> handleGoogleLoginWithFlow({
    required Future<UserType?> Function() onSelectUserType,
    required BuildContext context,
    void Function(String message)? onError,
    void Function(String message)? onSuccess,
  }) async {
    loginLogger.info('Starting Google login flow');
    state = state.copyWith(state: LoginState.loading, clearError: true);
    try {
      // Save timestamp before starting authentication
      final beforeAuth = DateTime.now();

      // First attempt Google login without user type
      final result = await _ref.read(loginWithGoogleProvider('').future);

      // Get current user information (con retry)
      var userData = await getUserWithRetry(_ref);
      if (userData['id'] == null || userData['id'].toString().isEmpty) {
        final msg = 'No se pudo obtener el ID del usuario tras login con Google. Intenta de nuevo.';
        loginLogger.severe(msg);
        state = state.copyWith(state: LoginState.error, errorMessage: msg);
        if (onError != null) onError(msg);
        return false;
      }
      final userId = userData['id'];

      // Check if the user exists in our custom database
      bool userExistsInCustomDB = false;
      try {
        await _ref.read(getUserByIdProvider(userId).future);
        userExistsInCustomDB = true;
      } catch (error) {
        if (error.toString().contains('Document with the requested ID could not be found')) {
          userExistsInCustomDB = false;
        } else {
          loginLogger.severe('Error verificando usuario en DB personalizada: $error');
          rethrow;
        }
      }

      // If the user already exists in the custom database, continue normally
      if (userExistsInCustomDB) {
        loginLogger.info('Usuario Google ya existe en DB personalizada: $userId');
        // Use centralized cleanup service after successful login
        _ref.read(stateCleanupServiceProvider).cleanupAfterLogin(reason: 'google login existing user');
        // Log extra to see the user authenticated after login
        final user = await _ref.read(getCurrentUserProvider.future);
        loginLogger.info('Usuario tras login (Google): $user');
        state = state.copyWith(state: LoginState.success, clearError: true);
        if (onSuccess != null) onSuccess(result['message'] ?? 'Inicio de sesión exitoso');
        return true;
      }

      // If the user does not exist in the custom database, we need to create the record
      // Check if the user is new or existing
      final isNewUserParams = IsNewUserParams(
        userCreatedAt: userData['createdAt'] ?? DateTime.now().toIso8601String(),
        beforeAuthTime: beforeAuth,
      );
      if (userData['createdAt'] == null) {
        final msg = 'Could not get the creation date of the user after Google login. Try again.';
        loginLogger.severe(msg);
        state = state.copyWith(state: LoginState.error, errorMessage: msg);
        if (onError != null) onError(msg);
        return false;
      }
      final isNewUser = await _ref.read(isNewUserProvider(isNewUserParams).future);

      // Request user type (both for new and existing users without a record in the DB)
      final selectedUserType = await onSelectUserType();
      if (selectedUserType == null) {
        loginLogger.warning('Login Google cancelado: tipo de usuario no seleccionado');
        state = state.copyWith(state: LoginState.initial);
        return false;
      }
      state = state.copyWith(selectedUserType: selectedUserType);

      if (isNewUser) {
        // Only for completely new users: update in Google Auth
        await _ref.read(loginWithGoogleProvider(selectedUserType.name).future);
        // Get the user info after the second login
        userData = await _ref.read(getCurrentUserProvider.future);

        // Add label according to the selected user type
        final labelParams = UpdateUserLabelsParams(
          userId: userData['id'],
          labels: [selectedUserType.name],
        );
        await _ref.read(updateUserLabelsProvider(labelParams).future);
      }

      // Create the record in the custom database (for new and existing users)
      final newUser = User(
        userId: userData['id'],
        name: userData['name'],
        email: userData['email'],
        password: '',
        userType: selectedUserType,
        creationDate: isNewUser ? DateTime.now() : DateTime.parse(userData['createdAt']),
        updateDate: DateTime.now(),
      );
      await _ref.read(addUserDbProvider(newUser).future);

      loginLogger.info('Google user registered in custom database: $userId');
      // Use centralized cleanup service after successful login
      _ref.read(stateCleanupServiceProvider).cleanupAfterLogin(reason: 'google login new user');
      // Log extra to see the user authenticated after login
      final user = await _ref.read(getCurrentUserProvider.future);
      loginLogger.info('Usuario tras login (Google): $user');
      state = state.copyWith(state: LoginState.success, clearError: true);
      if (onSuccess != null) onSuccess(result['message'] ?? 'Inicio de sesión exitoso');
      return true;
    } catch (error, stack) {
      loginLogger.severe('Error in Google login: $error', error, stack);
      state = state.copyWith(state: LoginState.error, errorMessage: error.toString());
      if (onError != null) onError(error.toString());
      return false;
    }
  }
} 