import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';

import 'package:realstatemanager/confg/logging_config.dart';
import 'package:realstatemanager/presentation/controllers/profile/profile_controller.dart';

/// Controlador específico para la pantalla de edición de perfil
class EditProfileController extends ChangeNotifier {
  final Ref _ref;
  static final Logger _logger = LoggingConfig.getLogger('EditProfileController');

  EditProfileController(this._ref);

  // Controladores de texto
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController companyNameController = TextEditingController();

  // Estado
  bool _isLoading = false;
  bool _isInitialized = false;
  String? _errorMessage;

  // Getters
  bool get isLoading => _isLoading;
  bool get isInitialized => _isInitialized;
  String? get errorMessage => _errorMessage;

  /// Inicializa los controladores con los datos del usuario actual
  void initializeForm() {
    final profileController = _ref.read(profileControllerProvider);
    
    if (profileController.userData != null && !_isInitialized) {
      nameController.text = profileController.userData!['name'] ?? '';
      emailController.text = profileController.userData!['email'] ?? '';
      
      // Llenar datos específicos según el tipo de usuario
      if (profileController.specificUserData != null) {
        final specificData = profileController.specificUserData!;
        phoneController.text = specificData['phone'] ?? '';
        addressController.text = specificData['address'] ?? '';
        
        if (profileController.userData!['userType'] == 'company') {
          companyNameController.text = specificData['companyName'] ?? '';
        }
      }
      
      _isInitialized = true;
      notifyListeners();
      
      _logger.info('Form initialized with user data');
    }
  }

  /// Reinicia el formulario con los datos originales
  void resetForm() {
    final profileController = _ref.read(profileControllerProvider);
    
    if (profileController.userData != null) {
      nameController.text = profileController.userData!['name'] ?? '';
      emailController.text = profileController.userData!['email'] ?? '';
      
      if (profileController.specificUserData != null) {
        final specificData = profileController.specificUserData!;
        phoneController.text = specificData['phone'] ?? '';
        addressController.text = specificData['address'] ?? '';
        
        if (profileController.userData!['userType'] == 'company') {
          companyNameController.text = specificData['companyName'] ?? '';
        }
      }
      
      _clearError();
      notifyListeners();
      
      _logger.info('Form reset to original data');
    }
  }

  /// Valida el formulario básico
  String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'El nombre es requerido';
    }
    if (value.trim().length < 2) {
      return 'El nombre debe tener al menos 2 caracteres';
    }
    return null;
  }

  /// Valida el email
  String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'El email es requerido';
    }
    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
      return 'Ingrese un email válido';
    }
    return null;
  }

  /// Valida el teléfono
  String? validatePhone(String? value) {
    if (value != null && value.isNotEmpty) {
      if (value.length < 10) {
        return 'El teléfono debe tener al menos 10 dígitos';
      }
    }
    return null;
  }

  /// Valida la dirección
  String? validateAddress(String? value) {
    if (value != null && value.isNotEmpty && value.length < 10) {
      return 'La dirección debe ser más específica';
    }
    return null;
  }

  /// Valida el nombre de la empresa
  String? validateCompanyName(String? value) {
    final profileController = _ref.read(profileControllerProvider);
    
    if (profileController.userData?['userType'] == 'company') {
      if (value == null || value.trim().isEmpty) {
        return 'El nombre de la empresa es requerido';
      }
    }
    return null;
  }

  /// Verifica si hay cambios en el formulario
  bool hasChanges() {
    final profileController = _ref.read(profileControllerProvider);
    
    if (profileController.userData == null) return false;
    
    final originalData = profileController.userData!;
    final originalSpecificData = profileController.specificUserData;
    
    // Verificar cambios en datos básicos
    if (nameController.text.trim() != (originalData['name'] ?? '')) return true;
    if (emailController.text.trim() != (originalData['email'] ?? '')) return true;
    
    // Verificar cambios en datos específicos
    if (originalSpecificData != null) {
      if (phoneController.text.trim() != (originalSpecificData['phone'] ?? '')) return true;
      if (addressController.text.trim() != (originalSpecificData['address'] ?? '')) return true;
      
      if (originalData['userType'] == 'company') {
        if (companyNameController.text.trim() != (originalSpecificData['companyName'] ?? '')) return true;
      }
    } else {
      // Si no hay datos específicos pero hay valores en los campos
      if (phoneController.text.trim().isNotEmpty) return true;
      if (addressController.text.trim().isNotEmpty) return true;
      if (companyNameController.text.trim().isNotEmpty) return true;
    }
    
    return false;
  }

  /// Guarda los cambios del perfil
  Future<bool> saveProfile() async {
    try {
      _setLoading(true);
      _clearError();
      
      final profileController = _ref.read(profileControllerProvider);
      
      // Guardar usando el método completo del ProfileController
      await profileController.updateUserProfile(
        name: nameController.text.trim(),
        email: emailController.text.trim(),
        phone: phoneController.text.trim().isEmpty ? null : phoneController.text.trim(),
        address: addressController.text.trim().isEmpty ? null : addressController.text.trim(),
        companyName: companyNameController.text.trim().isEmpty ? null : companyNameController.text.trim(),
      );
      
      _setLoading(false);
      _logger.info('Profile saved successfully');
      return true;
      
    } catch (error) {
      _setError('Error al guardar: $error');
      _setLoading(false);
      _logger.severe('Error saving profile: $error');
      return false;
    }
  }

  /// Obtiene los datos del usuario para mostrar en el header
  Map<String, String> getUserHeaderData() {
    final profileController = _ref.read(profileControllerProvider);
    
    return {
      'name': profileController.userData?['name'] ?? 'Usuario',
      'userType': profileController.getUserTypeDisplayName(
        profileController.userData?['userType']
      ),
    };
  }

  /// Obtiene información de styling del avatar
  Map<String, dynamic> getAvatarInfo() {
    final profileController = _ref.read(profileControllerProvider);
    
    return {
      'icon': profileController.getAvatarIcon(),
      'backgroundColor': profileController.getAvatarBackgroundColor(),
      'iconColor': profileController.getAvatarIconColor(),
    };
  }

  /// Obtiene el tipo de usuario actual
  String? getCurrentUserType() {
    final profileController = _ref.read(profileControllerProvider);
    return profileController.userData?['userType'];
  }

  /// Verifica si el usuario actual es de un tipo específico
  bool isUserType(String userType) {
    return getCurrentUserType() == userType;
  }

  /// Obtiene los campos que deben mostrarse según el tipo de usuario
  List<String> getVisibleFields() {
    final userType = getCurrentUserType();
    
    switch (userType) {
      case 'owner':
        return ['name', 'email', 'phone', 'address'];
      case 'company':
        return ['name', 'email', 'companyName', 'phone', 'address'];
      case 'operator':
        return ['name', 'email', 'phone'];
      default:
        return ['name', 'email'];
    }
  }

  /// Actualiza el estado de carga
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  /// Actualiza el mensaje de error
  void _setError(String? error) {
    _errorMessage = error;
    notifyListeners();
  }

  /// Limpia el mensaje de error
  void _clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    addressController.dispose();
    companyNameController.dispose();
    super.dispose();
  }
}

/// Provider del controlador de edición de perfil
final editProfileControllerProvider = ChangeNotifierProvider.autoDispose<EditProfileController>((ref) {
  return EditProfileController(ref);
});
