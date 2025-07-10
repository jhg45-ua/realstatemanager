import 'logging_config_auth_controllers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:realstatemanager/domain/models/models.dart';
import 'package:realstatemanager/presentation/providers/providers.dart';
import 'package:flutter/material.dart';

// Estados posibles del proceso de login
enum LoginState { initial, loading, success, error }

// Provider para el controlador de login
final loginControllerProvider = StateNotifierProvider<LoginController, LoginControllerState>((ref) {
  return LoginController(ref);
});

// Clase para el estado del controlador de login
class LoginControllerState {
  final LoginState state;
  final String? errorMessage;
  final UserType? selectedUserType;

  LoginControllerState({
    this.state = LoginState.initial,
    this.errorMessage,
    this.selectedUserType,
  });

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

// Clase para el controlador de login
class LoginController extends StateNotifier<LoginControllerState> {
  final Ref _ref;

  LoginController(this._ref) : super(LoginControllerState());

  // Maneja el cambio de tipo de usuario (para Google login)
  void onUserTypeChanged(UserType value) {
    final currentSelected = state.selectedUserType;
    if (currentSelected == value) {
      state = state.copyWith(clearSelectedUserType: true);
    } else {
      state = state.copyWith(selectedUserType: value);
    }
  }

  // Maneja el proceso de login con email y contraseña
  Future<bool> handleEmailLogin({required String email, required String password}) async {
    if (email.isEmpty || password.isEmpty) {
      loginLogger.warning('Intento de login con campos vacíos. Email: $email');
      state = state.copyWith(state: LoginState.error, errorMessage: 'Completa todos los campos');
      return false;
    }

    loginLogger.info('Iniciando login con email: $email');
    state = state.copyWith(state: LoginState.loading, clearError: true);

    try {
      final params = LoginParams(email: email, password: password);
      await _ref.read(loginUserProvider(params).future);
      loginLogger.info('Login exitoso para $email');
      state = state.copyWith(state: LoginState.success, clearError: true);
      return true;
    } catch (error, stack) {
      loginLogger.severe('Error en login para $email: $error', error, stack);
      state = state.copyWith(state: LoginState.error, errorMessage: error.toString());
      return false;
    }
  }

  // Maneja el proceso de login con Google, incluyendo el flujo de usuario nuevo
  Future<bool> handleGoogleLoginWithFlow({
    required Future<UserType?> Function() onSelectUserType,
    required BuildContext context,
    void Function(String message)? onError,
    void Function(String message)? onSuccess,
  }) async {
    loginLogger.info('Iniciando login con Google');
    state = state.copyWith(state: LoginState.loading, clearError: true);
    try {
      // Guardar la hora antes de iniciar la autenticación
      final beforeAuth = DateTime.now();

      // Primero intentar login con Google sin tipo de usuario
      final result = await _ref.read(loginWithGoogleProvider('').future);

      // Obtener información del usuario actual
      var userData = await _ref.read(getCurrentUserProvider.future);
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