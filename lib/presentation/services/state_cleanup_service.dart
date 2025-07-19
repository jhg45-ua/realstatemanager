import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';
import 'package:realstatemanager/confg/logging_config.dart';
import 'package:realstatemanager/presentation/providers/providers.dart';
import 'package:realstatemanager/presentation/controllers/controllers.dart';

// Centralized service to handle the invalidation and cleanup of state
// in the entire project. Provides unified methods to clean the state
// when changing profile, logging out, or when necessary to refresh data.
class StateCleanupService {
  static final Logger _logger = LoggingConfig.getLogger('StateCleanupService');
  final Ref _ref;

  StateCleanupService(this._ref);

  // Complete list of providers that must be invalidated when changing user
  // or logging out. This centralized list avoids duplication and ensures
  // consistency throughout the application.
  static final List<ProviderOrFamily> _userRelatedProviders = [
    // Authentication and current user providers
    getCurrentUserProvider,
    getUserByIdProvider,
    
    // Data providers specific to user type
    getOwnerByIdProvider,
    getCompanyByIdProvider,
    getOperatorByIdProvider,
    
    // State controller providers
    incidentControllerProvider,
    profileControllerProvider,
    
    // Data providers related to the user
    getCurrentUserApartmentsProvider,
  ];

  // List of providers that must be invalidated only in certain cases
  // (like profile update)
  static final List<ProviderOrFamily> _profileUpdateProviders = [
    getUserByIdProvider,
    getOwnerByIdProvider,
    getCompanyByIdProvider,
    getOperatorByIdProvider,
  ];

  // Cleans all state related to the current user.
  // It is mainly used for logout and profile change.
  // 
  // [clearControllers] - If true, also cleans the state of the controllers
  // [reason] - Reason for the cleanup for logging
  Future<void> cleanupUserState({
    bool clearControllers = true,
    String reason = 'unknown',
  }) async {
    _logger.info('=== CLEANUP USER STATE STARTED ===');
    _logger.info('Reason: $reason, Clear controllers: $clearControllers');

    try {
      // Clean controller state if requested
      if (clearControllers) {
        await _clearControllerStates();
      }

      // Invalidate all providers related to the user
      _invalidateUserProviders();

      _logger.info('=== CLEANUP USER STATE COMPLETED SUCCESSFULLY ===');
    } catch (error, stack) {
      _logger.severe('Error during user state cleanup: $error', error, stack);
      rethrow;
    }
  }

    // Cleans only the providers related to the user's profile.
  // It is mainly used for profile updates.
  // 
  // [reason] - Reason for the cleanup for logging
  void cleanupProfileData({String reason = 'profile update'}) {
    _logger.info('=== CLEANUP PROFILE DATA STARTED ===');
    _logger.info('Reason: $reason');

    try {
      // Invalidate only the profile data providers
      for (final provider in _profileUpdateProviders) {
        _ref.invalidate(provider);
        _logger.fine('Invalidated provider: ${provider.runtimeType}');
      }

      _logger.info('=== CLEANUP PROFILE DATA COMPLETED SUCCESSFULLY ===');
    } catch (error, stack) {
      _logger.severe('Error during profile data cleanup: $error', error, stack);
      rethrow;
    }
  }

  // Cleans the state after a successful login.
  // It is used to ensure that the data is refreshed correctly.
  // 
  // [reason] - Reason for the cleanup for logging
  void cleanupAfterLogin({String reason = 'login'}) {
    _logger.info('=== CLEANUP AFTER LOGIN STARTED ===');
    _logger.info('Reason: $reason');

    try {
      // Invalidate essential providers after login
      final loginProviders = [
        getCurrentUserProvider,
        getUserByIdProvider,
        getCurrentUserApartmentsProvider,
      ];

      for (final provider in loginProviders) {
        _ref.invalidate(provider);
        _logger.fine('Invalidated provider after login: ${provider.runtimeType}');
      }

      _logger.info('=== CLEANUP AFTER LOGIN COMPLETED SUCCESSFULLY ===');
    } catch (error, stack) {
      _logger.severe('Error during post-login cleanup: $error', error, stack);
      rethrow;
    }
  }

  // Cleans the entire application state (complete logout).
  // Includes cleaning of controllers and invalidation of all providers.
  // 
  // [reason] - Reason for the cleanup for logging
  Future<void> fullCleanup({String reason = 'logout'}) async {
    _logger.info('=== FULL CLEANUP STARTED ===');
    _logger.info('Reason: $reason');

    try {
      // Clean controller state
      await _clearControllerStates();

      // Invalidate all providers related to the user
      _invalidateUserProviders();

      _logger.info('=== FULL CLEANUP COMPLETED SUCCESSFULLY ===');
    } catch (error, stack) {
      _logger.severe('Error during full cleanup: $error', error, stack);
      rethrow;
    }
  }

  // Cleans the state of the controllers of the application
  Future<void> _clearControllerStates() async {
    _logger.info('Clearing controller states...');

    try {
      // Clean the state of the incident controller
      _ref.read(incidentControllerProvider.notifier).clearIncidents();
      _logger.fine('Incident controller state cleared');

      // Here you can add more controller cleanings as needed
      // For example:
      // _ref.read(someOtherControllerProvider.notifier).clearState();

      _logger.info('Controller states cleared successfully');
    } catch (error, stack) {
      _logger.warning('Error clearing controller states: $error', error, stack);
      // No rethrow here to not interrupt the cleanup process
    }
  }

  // Invalidate all providers related to the user
  void _invalidateUserProviders() {
    _logger.info('Invalidating user-related providers...');

    for (final provider in _userRelatedProviders) {
      try {
        _ref.invalidate(provider);
        _logger.fine('Invalidated provider: ${provider.runtimeType}');
      } catch (error) {
        _logger.warning('Failed to invalidate provider ${provider.runtimeType}: $error');
        // Continue with other providers even if one fails
      }
    }

    _logger.info('User-related providers invalidation completed');
  }

  // Get the list of providers that are invalidated for debugging
  List<String> getInvalidatedProviders() {
    return _userRelatedProviders.map((p) => p.runtimeType.toString()).toList();
  }

  // Get the list of profile providers for debugging
  List<String> getProfileProviders() {
    return _profileUpdateProviders.map((p) => p.runtimeType.toString()).toList();
  }
}

// Provider for the state cleanup service
final stateCleanupServiceProvider = Provider<StateCleanupService>((ref) {
  return StateCleanupService(ref);
}); 