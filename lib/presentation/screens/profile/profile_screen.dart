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
      appBar: AppBar(
        title: const Text('Mi Perfil'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      extendBodyBehindAppBar: true,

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
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              strokeWidth: 3,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              'Cargando perfil...',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      );
    }

    if (errorMessage != null) {
      return Center(
        child: Container(
          margin: const EdgeInsets.all(24),
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: Colors.red.shade50,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.red.shade200),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.red.shade100,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.error_outline,
                  size: 48,
                  color: Colors.red.shade600,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Error al cargar datos',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.red.shade700,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                errorMessage!,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.red.shade600,
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _loadUserData,
                icon: const Icon(Icons.refresh),
                label: const Text('Reintentar'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red.shade600,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return SingleChildScrollView(
      child: Column(
        children: [
          // Header con avatar y información principal
          _buildProfileHeader(),
          
          // Contenido principal
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                // Información del usuario principal
                _buildModernDataSection(
                  title: 'Información Personal',
                  data: userData!,
                  icon: Icons.person_outline,
                  gradient: LinearGradient(
                    colors: [
                      Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                      Theme.of(context).colorScheme.primary.withValues(alpha: 0.05),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                
                const SizedBox(height: 20),
                
                // Información específica según el tipo de usuario
                if (specificUserData != null)
                  _buildModernDataSection(
                    title: _getSpecificDataTitle(),
                    data: specificUserData!,
                    icon: _getSpecificDataIcon(),
                    gradient: LinearGradient(
                      colors: [
                        Theme.of(context).colorScheme.secondary.withValues(alpha: 0.1),
                        Theme.of(context).colorScheme.secondary.withValues(alpha: 0.05),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                
                const SizedBox(height: 20),
                
                // Acciones rápidas
                _buildQuickActions(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileHeader() {
    final userName = userData?['name'] ?? 'Usuario';
    final userEmail = userData?['email'] ?? '';
    final userType = _getUserTypeDisplayName(userData?['userType']);
    
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Theme.of(context).colorScheme.primary,
            Theme.of(context).colorScheme.primary.withValues(alpha: 0.8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
          child: Column(
            children: [
              // Avatar
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: _getAvatarBackgroundColor(userData?['userType']),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.2),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Icon(
                  _getAvatarIcon(userData?['userType']),
                  size: 50,
                  color: _getAvatarIconColor(userData?['userType']),
                ),
              ),
              
              const SizedBox(height: 16),
              
              // Nombre
              Text(
                userName,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              
              const SizedBox(height: 4),
              
              // Email
              if (userEmail.isNotEmpty)
                Text(
                  userEmail,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                  textAlign: TextAlign.center,
                ),
              
              const SizedBox(height: 8),
              
              // Tipo de usuario
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.3),
                    width: 1,
                  ),
                ),
                child: Text(
                  userType,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildModernDataSection({
    required String title,
    required Map<String, dynamic> data,
    required IconData icon,
    required Gradient gradient,
  }) {
    // Filtrar solo los campos básicos según el tipo de sección
    Map<String, dynamic> filteredData;
    
    if (title == 'Información Personal') {
      filteredData = _getBasicUserData(data);
    } else {
      filteredData = _getBasicSpecificData(data);
    }

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header de la sección
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    icon,
                    size: 24,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 20),
            
            // Datos
            ...filteredData.entries.map((entry) => _buildModernDataRow(entry.key, entry.value)),
          ],
        ),
      ),
    );
  }

  Widget _buildModernDataRow(String key, dynamic value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Ícono indicativo
          Container(
            margin: const EdgeInsets.only(top: 2),
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.6),
              shape: BoxShape.circle,
            ),
          ),
          
          const SizedBox(width: 12),
          
          // Contenido
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  key,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).colorScheme.primary,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value?.toString() ?? 'No especificado',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.tertiary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.settings_outlined,
                  size: 24,
                  color: Theme.of(context).colorScheme.tertiary,
                ),
              ),
              const SizedBox(width: 16),
              Text(
                'Acciones Rápidas',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 20),
          
          // Botones de acción
          Row(
            children: [
              Expanded(
                child: _buildActionButton(
                  icon: Icons.edit_outlined,
                  label: 'Editar Perfil',
                  onTap: () {
                    // TODO: Implementar edición de perfil
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Función en desarrollo'),
                        duration: Duration(seconds: 2),
                      ),
                    );
                  },
                ),
              ),
              
              const SizedBox(width: 12),
              
              Expanded(
                child: _buildActionButton(
                  icon: Icons.refresh_outlined,
                  label: 'Actualizar',
                  onTap: _loadUserData,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.2),
            ),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                size: 28,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 8),
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).colorScheme.primary,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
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

  IconData _getAvatarIcon(String? userType) {
    switch (userType) {
      case 'owner':
        return Icons.home_outlined; // Ícono de casa para propietarios
      case 'company':
        return Icons.business_outlined; // Ícono de edificio para empresas
      case 'operator':
        return Icons.engineering_outlined; // Ícono de ingeniero/operario
      default:
        return Icons.person_outlined; // Ícono por defecto
    }
  }

  Color _getAvatarBackgroundColor(String? userType) {
    switch (userType) {
      case 'owner':
        return Colors.green.shade50; // Verde suave para propietarios
      case 'company':
        return Colors.blue.shade50; // Azul suave para empresas
      case 'operator':
        return Colors.orange.shade50; // Naranja suave para operarios
      default:
        return Colors.grey.shade50; // Gris suave por defecto
    }
  }

  Color _getAvatarIconColor(String? userType) {
    switch (userType) {
      case 'owner':
        return Colors.green.shade600; // Verde para propietarios
      case 'company':
        return Colors.blue.shade600; // Azul para empresas
      case 'operator':
        return Colors.orange.shade600; // Naranja para operarios
      default:
        return Colors.grey.shade600; // Gris por defecto
    }
  }
}