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
      signupLogger.warning('Attempt to sign up with empty fields. Email: $email, Name: $name');
      state = state.copyWith(state: SignupState.error, errorMessage: 'Please fill in all fields');
      return false;
    }
    signupLogger.info('Starting signup for $email');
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
      
      signupLogger.info('Appwrite user created successfully with ID: $userId');
      
      // Verificar si el usuario ya existe en nuestra base de datos personalizada
      bool userExistsInCustomDB = false;
      try {
        await _ref.read(getUserByIdProvider(userId).future);
        userExistsInCustomDB = true;
        signupLogger.warning('User already exists in custom DB: $userId');
      } catch (error) {
        if (error.toString().contains('Document with the requested ID could not be found')) {
          userExistsInCustomDB = false;
          signupLogger.info('User does not exist in custom DB, will create: $userId');
        } else {
          signupLogger.severe('Error checking user in custom DB: $error');
          rethrow;
        }
      }
      
      // Solo añadir etiquetas y crear documento si no existe en la DB personalizada
      if (!userExistsInCustomDB) {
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
        signupLogger.info('User created in custom DB successfully for $email');
      } else {
        signupLogger.info('User already exists in custom DB, skipping creation for $email');
      }
      
      signupLogger.info('Signup process completed for $email');
      // Actualizar estado a éxito
      state = state.copyWith(
        state: SignupState.success,
        clearError: true
      );
      return true;
    } catch (error, stack) {
      signupLogger.severe('Signup error for $email: $error', error, stack);
      // Actualizar estado a error
      state = state.copyWith(
        state: SignupState.error,
        errorMessage: error.toString()
      );
      return false;
    }
  }
} 