import 'logging_config_auth_controllers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:realstatemanager/domain/models/models.dart';
import 'package:realstatemanager/presentation/providers/providers.dart';

// Possible states for the signup process
enum SignupState { initial, loading, success, error }

// Provider for the signup controller
final signupControllerProvider = StateNotifierProvider<SignupController, SignupControllerState>((ref) {
  return SignupController(ref);
});

// State class for the signup controller
// Manages the current state, error messages, and selected user type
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

// Signup controller that manages the signup process
class SignupController extends StateNotifier<SignupControllerState> {
  final Ref _ref;
  
  SignupController(this._ref) : super(SignupControllerState());
  
  // Handles the change of user type
  void onUserTypeChanged(UserType value) {
    final currentSelected = state.selectedUserType;
    
    // If the selected type is the same, deselect it
    if (currentSelected == value) {
      state = state.copyWith(clearSelectedUserType: true);
    } else {
      state = state.copyWith(selectedUserType: value);
    }
  }
  
  // Handles the signup process
  Future<bool> handleSignup({
    required String email, 
    required String password,
    required String name,
  }) async {
    // Basic validation
    if (email.isEmpty || password.isEmpty || name.isEmpty || state.selectedUserType == null) {
      signupLogger.warning('Attempt to sign up with empty fields. Email: $email, Name: $name');
      state = state.copyWith(state: SignupState.error, errorMessage: 'Please fill in all fields');
      return false;
    }
    signupLogger.info('Starting signup for $email');
    // Update state to loading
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
      // Call the use case for the registration
      final result = await _ref.read(signupUserProvider(params).future);
      final userId = result['userId']!;
      
      signupLogger.info('Appwrite user created successfully with ID: $userId');
      
      // Check if the user already exists in our custom database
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
      
      // Only add labels and create document if the user does not exist in the custom database
      if (!userExistsInCustomDB) {
        // Add label according to the selected user type
        final labelParams = UpdateUserLabelsParams(
          userId: userId,
          labels: [state.selectedUserType!.name],
        );
        await _ref.read(updateUserLabelsProvider(labelParams).future);
        
        // Save in the custom database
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
      // Update state to success
      state = state.copyWith(
        state: SignupState.success,
        clearError: true
      );
      return true;
    } catch (error, stack) {
      signupLogger.severe('Signup error for $email: $error', error, stack);
      // Update state to error
      state = state.copyWith(
        state: SignupState.error,
        errorMessage: error.toString()
      );
      return false;
    }
  }
} 