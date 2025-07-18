import 'logging_config_auth_controllers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:realstatemanager/domain/models/models.dart';
import 'package:realstatemanager/presentation/providers/providers.dart';
import 'package:flutter/material.dart';

/// Possible states for the login process
enum LoginState { initial, loading, success, error }

/// Provider for the login controller
final loginControllerProvider = StateNotifierProvider<LoginController, LoginControllerState>((ref) {
  return LoginController(ref);
});

/// State class for the login controller
/// Manages the current state, error messages, and selected user type
class LoginControllerState {
  final LoginState state;
  final String? errorMessage;
  final UserType? selectedUserType;

  LoginControllerState({
    this.state = LoginState.initial,
    this.errorMessage,
    this.selectedUserType,
  });

  /// Creates a copy of the current state with updated values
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

/// Login controller that manages authentication state and operations
class LoginController extends StateNotifier<LoginControllerState> {
  final Ref _ref;

  LoginController(this._ref) : super(LoginControllerState());

  /// Handles user type selection change (for Google login)
  /// Toggles selection if same type is selected again
  void onUserTypeChanged(UserType value) {
    final currentSelected = state.selectedUserType;
    if (currentSelected == value) {
      state = state.copyWith(clearSelectedUserType: true);
    } else {
      state = state.copyWith(selectedUserType: value);
    }
  }

  /// Handles email and password login process
  /// Returns true if login is successful, false otherwise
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
      // Invalida los providers de usuario tras login exitoso
      _ref.invalidate(getCurrentUserProvider);
      _ref.invalidate(getUserByIdProvider);
      // Log extra para ver el usuario autenticado tras login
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

  /// Intenta obtener el usuario varias veces tras login con Google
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

  /// Handles Google login process including new user flow
  /// Manages the complete flow including user type selection for new users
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

      // Verificar si el usuario existe en nuestra base de datos personalizada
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

      // Si el usuario ya existe en la DB personalizada, continuar normalmente
      if (userExistsInCustomDB) {
        loginLogger.info('Usuario Google ya existe en DB personalizada: $userId');
        // Invalida los providers de usuario tras login exitoso
        _ref.invalidate(getCurrentUserProvider);
        _ref.invalidate(getUserByIdProvider);
        // Log extra para ver el usuario autenticado tras login
        final user = await _ref.read(getCurrentUserProvider.future);
        loginLogger.info('Usuario tras login (Google): $user');
        state = state.copyWith(state: LoginState.success, clearError: true);
        if (onSuccess != null) onSuccess(result['message'] ?? 'Inicio de sesión exitoso');
        return true;
      }

      // Si no existe en la DB personalizada, necesitamos crear el registro
      // Verificar si es usuario nuevo o existente
      final isNewUserParams = IsNewUserParams(
        userCreatedAt: userData['createdAt'] ?? DateTime.now().toIso8601String(),
        beforeAuthTime: beforeAuth,
      );
      if (userData['createdAt'] == null) {
        final msg = 'No se pudo obtener la fecha de creación del usuario tras login con Google. Intenta de nuevo.';
        loginLogger.severe(msg);
        state = state.copyWith(state: LoginState.error, errorMessage: msg);
        if (onError != null) onError(msg);
        return false;
      }
      final isNewUser = await _ref.read(isNewUserProvider(isNewUserParams).future);

      // Pedir tipo de usuario (tanto para nuevos como para existentes sin registro en DB)
      final selectedUserType = await onSelectUserType();
      if (selectedUserType == null) {
        loginLogger.warning('Login Google cancelado: tipo de usuario no seleccionado');
        state = state.copyWith(state: LoginState.initial);
        return false;
      }
      state = state.copyWith(selectedUserType: selectedUserType);

      if (isNewUser) {
        // Solo para usuarios completamente nuevos: actualizar en Google Auth
        await _ref.read(loginWithGoogleProvider(selectedUserType.name).future);
        // Volver a obtener la info del usuario tras el segundo login
        userData = await _ref.read(getCurrentUserProvider.future);

        // Añadir etiqueta según el tipo de usuario seleccionado
        final labelParams = UpdateUserLabelsParams(
          userId: userData['id'],
          labels: [selectedUserType.name],
        );
        await _ref.read(updateUserLabelsProvider(labelParams).future);
      }

      // Crear el registro en la base de datos personalizada (para nuevos y existentes)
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

      loginLogger.info('Usuario Google registrado en DB personalizada: $userId');
      // Invalida los providers de usuario tras login exitoso
      _ref.invalidate(getCurrentUserProvider);
      _ref.invalidate(getUserByIdProvider);
      // Log extra para ver el usuario autenticado tras login
      final user = await _ref.read(getCurrentUserProvider.future);
      loginLogger.info('Usuario tras login (Google): $user');
      state = state.copyWith(state: LoginState.success, clearError: true);
      if (onSuccess != null) onSuccess(result['message'] ?? 'Inicio de sesión exitoso');
      return true;
    } catch (error, stack) {
      loginLogger.severe('Error en login con Google: $error', error, stack);
      state = state.copyWith(state: LoginState.error, errorMessage: error.toString());
      if (onError != null) onError(error.toString());
      return false;
    }
  }
} 