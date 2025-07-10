import 'logging_config_auth_controllers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:realstatemanager/domain/models/models.dart';
import 'package:realstatemanager/presentation/providers/providers.dart';

// Estados posibles del proceso de registro
enum SignupState { initial, loading, success, error }

// Provider para el controlador de registro
final signupControllerProvider = StateNotifierProvider<SignupController, SignupControllerState>((ref) {
  return SignupController(ref);
});

// Clase para el estado del controlador de registro
class SignupControllerState {
  final SignupState state;
  final String? errorMessage;
  final UserType? selectedUserType;
  
  SignupControllerState({ this.state = SignupState.initial, this.errorMessage, this.selectedUserType });
  
  SignupControllerState copyWith({
    SignupState? state,
    String? errorMessage,
    UserType? selectedUserType,
    bool clearError = false,
    bool clearSelectedUserType = false,
  }) {
    return SignupControllerState(
      state: state ?? this.state,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      selectedUserType: clearSelectedUserType ? null : selectedUserType ?? this.selectedUserType,
    );
  }
}

// Clase para el controlador de registro
class SignupController extends StateNotifier<SignupControllerState> {
  final Ref _ref;
  
  SignupController(this._ref) : super(SignupControllerState());
  
  // Maneja el cambio de tipo de usuario
  void onUserTypeChanged(UserType value) {
    final currentSelected = state.selectedUserType;
    
    // Si el tipo seleccionado es el mismo, lo deseleccionamos
    if (currentSelected == value) {
      state = state.copyWith(clearSelectedUserType: true);
    } else {
      state = state.copyWith(selectedUserType: value);
    }
  }
  
  // Maneja el proceso de registro
  Future<bool> handleSignup({
    required String email, 
    required String password,
    required String name,
  }) async {
    // Validación básica
    if (email.isEmpty || password.isEmpty || name.isEmpty || state.selectedUserType == null) {
      signupLogger.warning('Intento de registro con campos vacíos. Email: $email, Name: $name');
      state = state.copyWith(state: SignupState.error, errorMessage: 'Completa todos los campos');
      return false;
    }
    signupLogger.info('Iniciando registro para $email');
    // Actualizar estado a cargando
    state = state.copyWith(
      state: SignupState.loading,
      clearError: true
    );
    try {
      final params = SignupParams(
        email: email,
        password: password,
        userType: state.selectedUserType!.name,
        name: name,
      );
      // Llamar al caso de uso para el registro
      final result = await _ref.read(signupUserProvider(params).future);
      final userId = result['userId']!;
      // Añadir etiqueta según el tipo de usuario seleccionado
      final labelParams = UpdateUserLabelsParams(
        userId: userId,
        labels: [state.selectedUserType!.name],
      );
      await _ref.read(updateUserLabelsProvider(labelParams).future);
      // Guardar en la base de datos personalizada
      final user = User(
        userId: userId,
        name: name,
        email: email,
        password: '',
        userType: state.selectedUserType!,
        creationDate: DateTime.now(),
        updateDate: DateTime.now(),
      );
      await _ref.read(addUserDbProvider(user).future);
      signupLogger.info('Registro exitoso para $email');
      // Actualizar estado a éxito
      state = state.copyWith(
        state: SignupState.success,
        clearError: true
      );
      return true;
    } catch (error, stack) {
      signupLogger.severe('Error en registro para $email: $error', error, stack);
      // Actualizar estado a error
      state = state.copyWith(
        state: SignupState.error,
        errorMessage: error.toString()
      );
      return false;
    }
  }
} 