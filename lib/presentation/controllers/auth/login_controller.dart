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
      state = state.copyWith(state: LoginState.error, errorMessage: 'Completa todos los campos');
      return false;
    }

    state = state.copyWith(state: LoginState.loading, clearError: true);

    try {
      final params = LoginParams(email: email, password: password);
      await _ref.read(loginUserProvider(params).future);
      state = state.copyWith(state: LoginState.success, clearError: true);
      return true;
    } catch (error) {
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
    state = state.copyWith(state: LoginState.loading, clearError: true);
    try {
      // Guardar la hora antes de iniciar la autenticación
      final beforeAuth = DateTime.now();

      // Primero intentar login con Google sin tipo de usuario
      final result = await _ref.read(loginWithGoogleProvider('').future);

      // Obtener información del usuario actual
      var userData = await _ref.read(getCurrentUserProvider.future);

      // Verificar si el usuario ya tiene un tipo asignado en la base de datos
      final existingUserType = userData['userType'];
      if (existingUserType != null && existingUserType.isNotEmpty) {
        // Si ya tiene tipo asignado, no es necesario pedirlo de nuevo
        state = state.copyWith(state: LoginState.success, clearError: true);
        if (onSuccess != null) onSuccess(result['message'] ?? 'Inicio de sesión exitoso');
        return true;
      }

      // Si no tiene tipo asignado, verificar si es usuario nuevo
      final isNewUserParams = IsNewUserParams(
        userCreatedAt: userData['createdAt'] ?? DateTime.now().toIso8601String(),
        beforeAuthTime: beforeAuth,
      );
      final isNewUser = await _ref.read(isNewUserProvider(isNewUserParams).future);

      if (isNewUser) {
        // Si es nuevo, pedir tipo de usuario
        final selectedUserType = await onSelectUserType();
        if (selectedUserType == null) {
          state = state.copyWith(state: LoginState.initial);
          return false;
        }
        state = state.copyWith(selectedUserType: selectedUserType);

        // Actualizar el tipo de usuario en Google
        await _ref.read(loginWithGoogleProvider(selectedUserType.name).future);
        // Volver a obtener la info del usuario tras el segundo login
        userData = await _ref.read(getCurrentUserProvider.future);

        // Añadir etiqueta según el tipo de usuario seleccionado
        final labelParams = UpdateUserLabelsParams(
          userId: userData['id'],
          labels: [selectedUserType.name],
        );
        await _ref.read(updateUserLabelsProvider(labelParams).future);

        // Guardar en la base de datos personalizada
        final newUser = User(
          userId: userData['id'],
          name: userData['name'],
          email: userData['email'],
          password: '',
          userType: selectedUserType,
          creationDate: DateTime.now(),
          updateDate: DateTime.now(),
        );
        await _ref.read(addUserDbProvider(newUser).future);
      }

      state = state.copyWith(state: LoginState.success, clearError: true);
      if (onSuccess != null) onSuccess(result['message'] ?? 'Inicio de sesión exitoso');
      return true;
    } catch (error) {
      state = state.copyWith(state: LoginState.error, errorMessage: error.toString());
      if (onError != null) onError(error.toString());
      return false;
    }
  }
} 