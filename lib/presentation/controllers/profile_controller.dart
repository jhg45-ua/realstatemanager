import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:realstatemanager/presentation/providers/auth_provider.dart';
import 'package:realstatemanager/presentation/providers/db_provider.dart';

class ProfileController extends ChangeNotifier {
  final Ref _ref;
  
  ProfileController(this._ref);

  // Estado
  Map<String, dynamic>? _userData;
  Map<String, dynamic>? _specificUserData;
  String? _errorMessage;
  bool _isLoading = true;
  String? _currentUserId;

  // Getters
  Map<String, dynamic>? get userData => _userData;
  Map<String, dynamic>? get specificUserData => _specificUserData;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _isLoading;

  /// Carga los datos del usuario actual
  Future<void> loadUserData() async {
    try {
      _setLoading(true);
      _setError(null);

      // Obtenemos el usuario actual para tener su ID
      final currentUser = await _ref.read(getCurrentUserProvider.future);
      final userId = currentUser['id'];
      
      // Si el usuario cambió, limpiamos los datos anteriores
      if (_currentUserId != userId) {
        _clearUserData();
        _currentUserId = userId;
        
        // Invalidar los providers de datos del usuario anterior
        _ref.invalidate(getUserByIdProvider);
        _ref.invalidate(getOwnerByIdProvider);
        _ref.invalidate(getCompanyByIdProvider);
        _ref.invalidate(getOperatorByIdProvider);
      }
      
      // Obtenemos los datos completos de la base de datos
      final userDbData = await _ref.read(getUserByIdProvider(userId).future);
      
      Map<String, dynamic>? specificData;
      
      // Según el tipo de usuario, obtenemos sus datos específicos
      specificData = await _loadSpecificUserData(userId, userDbData['userType']);
      
      _userData = userDbData;
      _specificUserData = specificData;
      _setLoading(false);
      
    } catch (error) {
      _setError(error.toString());
      _setLoading(false);
    }
  }

  /// Carga los datos específicos según el tipo de usuario
  Future<Map<String, dynamic>?> _loadSpecificUserData(String userId, String userType) async {
    Map<String, dynamic>? specificData;
    
    switch (userType) {
      case 'owner':
        specificData = await _ref.read(getOwnerByIdProvider(userId).future);
        break;
      case 'company':
        specificData = await _ref.read(getCompanyByIdProvider(userId).future);
        break;
      case 'operator':
        specificData = await _ref.read(getOperatorByIdProvider(userId).future);
        
        // Para operarios, extraer el nombre de la empresa si existe companyId
        if (specificData != null && specificData.containsKey('companyId')) {
          try {
            final companyData = specificData['companyId'];
            if (companyData is Map<String, dynamic> && companyData.containsKey('companyName')) {
              specificData['companyName'] = companyData['companyName'] ?? 'Empresa sin nombre';
              if (kDebugMode) {
                print('DEBUG - Nombre de la empresa obtenido: ${specificData['companyName']}');
              }
            } else {
              specificData['companyName'] = 'Empresa no disponible';
            }
          } catch (companyError) {
            if (kDebugMode) {
              print('Error extrayendo datos de la empresa: $companyError');
            }
            specificData['companyName'] = 'Empresa no disponible';
          }
        }
        break;
    }
    
    return specificData;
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

  /// Limpia los datos del usuario
  void _clearUserData() {
    _userData = null;
    _specificUserData = null;
    notifyListeners();
  }

  /// Obtiene los datos básicos del usuario para mostrar
  Map<String, dynamic> getBasicUserData() {
    if (_userData == null) return {};
    
    return {
      'Nombre': _userData!['name'],
      'Email': _userData!['email'],
      'Tipo de Usuario': getUserTypeDisplayName(_userData!['userType']),
      'Fecha de Registro': formatDate(_userData!['creationDate']),
    };
  }

  /// Obtiene los datos específicos básicos según el tipo de usuario
  Map<String, dynamic> getBasicSpecificData() {
    if (_specificUserData == null || _userData == null) return {};
    
    final userType = _userData!['userType'];
    
    switch (userType) {
      case 'owner':
        return {
          'Dirección': _specificUserData!['address'] ?? 'No especificada',
          'Teléfono': _specificUserData!['phone'] ?? 'No especificado',
        };
      case 'company':
        return {
          'Nombre de la Compañía': _specificUserData!['companyName'] ?? 'No especificado',
          'Dirección': _specificUserData!['address'] ?? 'No especificada',
          'Teléfono': _specificUserData!['phone'] ?? 'No especificado',
        };
      case 'operator':
        return {
          'Teléfono': _specificUserData!['phone'] ?? 'No especificado',
          'Empresa': _specificUserData!['companyName'] ?? 'No asignado',
        };
      default:
        return {};
    }
  }

  /// Convierte el tipo de usuario a un nombre legible
  String getUserTypeDisplayName(String? userType) {
    switch (userType) {
      case 'owner':
        return 'Propietario';
      case 'company':
        return 'Empresa';
      case 'operator':
        return 'Operario';
      default:
        return 'No especificado';
    }
  }

  /// Formatea una fecha para mostrar
  String formatDate(String? dateString) {
    if (dateString == null) return 'No disponible';
    
    try {
      final date = DateTime.parse(dateString);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return 'Fecha inválida';
    }
  }

  /// Obtiene el título para la sección de datos específicos
  String getSpecificDataTitle() {
    if (_userData?['userType'] == 'owner') return 'Datos del Propietario';
    if (_userData?['userType'] == 'company') return 'Datos de la Compañía';
    if (_userData?['userType'] == 'operator') return 'Datos del Operador';
    return 'Datos Específicos';
  }

  /// Obtiene el ícono para la sección de datos específicos
  IconData getSpecificDataIcon() {
    if (_userData?['userType'] == 'owner') return Icons.home;
    if (_userData?['userType'] == 'company') return Icons.business;
    if (_userData?['userType'] == 'operator') return Icons.build;
    return Icons.info;
  }

  /// Obtiene el ícono del avatar según el tipo de usuario
  IconData getAvatarIcon() {
    switch (_userData?['userType']) {
      case 'owner':
        return Icons.home_outlined;
      case 'company':
        return Icons.business_outlined;
      case 'operator':
        return Icons.engineering_outlined;
      default:
        return Icons.person_outlined;
    }
  }

  /// Obtiene el color de fondo del avatar según el tipo de usuario
  Color getAvatarBackgroundColor() {
    switch (_userData?['userType']) {
      case 'owner':
        return Colors.green.shade50;
      case 'company':
        return Colors.blue.shade50;
      case 'operator':
        return Colors.orange.shade50;
      default:
        return Colors.grey.shade50;
    }
  }

  /// Obtiene el color del ícono del avatar según el tipo de usuario
  Color getAvatarIconColor() {
    switch (_userData?['userType']) {
      case 'owner':
        return Colors.green.shade600;
      case 'company':
        return Colors.blue.shade600;
      case 'operator':
        return Colors.orange.shade600;
      default:
        return Colors.grey.shade600;
    }
  }
}

/// Provider del controlador de perfil
final profileControllerProvider = ChangeNotifierProvider<ProfileController>((ref) {
  return ProfileController(ref);
});
