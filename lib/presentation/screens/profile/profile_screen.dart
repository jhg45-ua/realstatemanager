import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:realstatemanager/presentation/widgets/widgets.dart';
import 'package:realstatemanager/presentation/providers/auth_provider.dart';
import 'package:realstatemanager/presentation/providers/db_provider.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  static const String name = 'profile_screen';

  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  Map<String, dynamic>? userData;
  Map<String, dynamic>? specificUserData;
  String? errorMessage;
  bool isLoading = true;
  String? currentUserId;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });

      // Primero obtenemos el usuario actual para tener su ID
      final currentUser = await ref.read(getCurrentUserProvider.future);
      final userId = currentUser['id'];
      
      // Si el usuario cambió, limpiamos los datos anteriores e invalidamos providers
      if (currentUserId != userId) {
        setState(() {
          userData = null;
          specificUserData = null;
          currentUserId = userId;
        });
        
        // Invalidar los providers de datos del usuario anterior
        ref.invalidate(getUserByIdProvider);
        ref.invalidate(getOwnerByIdProvider);
        ref.invalidate(getCompanyByIdProvider);
        ref.invalidate(getOperatorByIdProvider);
      }
      
      // Luego usamos ese ID para obtener los datos completos de la base de datos
      final userDbData = await ref.read(getUserByIdProvider(userId).future);
      
      Map<String, dynamic>? specificData;
      
      // Según el tipo de usuario, obtenemos sus datos específicos
      if (userDbData['userType'] == 'owner') {
        specificData = await ref.read(getOwnerByIdProvider(userId).future);
      } else if (userDbData['userType'] == 'company') {
        specificData = await ref.read(getCompanyByIdProvider(userId).future);
      } else if (userDbData['userType'] == 'operator') {
        specificData = await ref.read(getOperatorByIdProvider(userId).future);
        
        // Para operarios, extraer el nombre de la empresa si existe companyId
        if (specificData != null && specificData.containsKey('companyId')) {
          try {
            // companyId ya es un objeto con los datos de la empresa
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
      }
      
      setState(() {
        userData = userDbData;
        specificUserData = specificData;
        isLoading = false;
      });
      
    } catch (error) {
      setState(() {
        errorMessage = error.toString();
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final getCurrentUser = ref.watch(getCurrentUserProvider);

    return Scaffold(
      appBar: CustomAppbar(title: getCurrentUser.when(
        data: (data) => 'Perfil ${data['name']}',
        error: (error, stackTrace) => 'Error',
        loading: () => 'Cargando...',
      )),

      body: UnfocusOnTap(
        child: getCurrentUser.when(
          data: (currentUser) {
            final userId = currentUser['id'];
            // Si el usuario cambió, recargar datos
            if (currentUserId != userId) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                _loadUserData();
              });
            }
            return _buildProfileContent();
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) => Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error, size: 64, color: Colors.red),
                const SizedBox(height: 16),
                Text('Error al cargar usuario'),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    ref.invalidate(getCurrentUserProvider);
                  },
                  child: const Text('Reintentar'),
                ),
              ],
            ),
          ),
        ),
      ),

      bottomNavigationBar: CustomNavigationBar(),
    );
  }

  Widget _buildProfileContent() {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              'Error al cargar datos',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                errorMessage!,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadUserData,
              child: const Text('Reintentar'),
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Información del usuario principal
          _buildDataSection(
            title: 'Datos del Usuario',
            data: userData!,
            icon: Icons.person,
          ),
          
          const SizedBox(height: 24),
          
          // Información específica según el tipo de usuario
          if (specificUserData != null)
            _buildDataSection(
              title: _getSpecificDataTitle(),
              data: specificUserData!,
              icon: _getSpecificDataIcon(),
            ),
        ],
      ),
    );
  }

  Widget _buildDataSection({
    required String title,
    required Map<String, dynamic> data,
    required IconData icon,
  }) {
    // Filtrar solo los campos básicos según el tipo de sección
    Map<String, dynamic> filteredData;
    
    if (title == 'Datos del Usuario') {
      filteredData = _getBasicUserData(data);
    } else {
      filteredData = _getBasicSpecificData(data);
    }

    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 24),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...filteredData.entries.map((entry) => _buildDataRow(entry.key, entry.value)),
          ],
        ),
      ),
    );
  }

  Map<String, dynamic> _getBasicUserData(Map<String, dynamic> data) {
    return {
      'Nombre': data['name'],
      'Email': data['email'],
      'Tipo de Usuario': _getUserTypeDisplayName(data['userType']),
      'Fecha de Registro': _formatDate(data['creationDate']),
    };
  }

  Map<String, dynamic> _getBasicSpecificData(Map<String, dynamic> data) {
    final userType = userData?['userType'];
    
    if (userType == 'owner') {
      return {
        'Dirección': data['address'] ?? 'No especificada',
        'Teléfono': data['phone'] ?? 'No especificado',
      };
    } else if (userType == 'company') {
      return {
        'Nombre de la Compañía': data['companyName'] ?? 'No especificado',
        'Dirección': data['address'] ?? 'No especificada',
        'Teléfono': data['phone'] ?? 'No especificado',
      };
    } else if (userType == 'operator') {
      return {
        'Teléfono': data['phone'] ?? 'No especificado',
        'Empresa': data['companyName'] ?? 'No asignado',
      };
    }
    
    return {};
  }

  String _getUserTypeDisplayName(String? userType) {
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

  String _formatDate(String? dateString) {
    if (dateString == null) return 'No disponible';
    
    try {
      final date = DateTime.parse(dateString);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return 'Fecha inválida';
    }
  }

  Widget _buildDataRow(String key, dynamic value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              key,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value?.toString() ?? 'N/A',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }

  String _getSpecificDataTitle() {
    if (userData?['userType'] == 'owner') return 'Datos del Propietario';
    if (userData?['userType'] == 'company') return 'Datos de la Compañía';
    if (userData?['userType'] == 'operator') return 'Datos del Operador';
    return 'Datos Específicos';
  }

  IconData _getSpecificDataIcon() {
    if (userData?['userType'] == 'owner') return Icons.home;
    if (userData?['userType'] == 'company') return Icons.business;
    if (userData?['userType'] == 'operator') return Icons.build;
    return Icons.info;
  }
}