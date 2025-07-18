import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:logging/logging.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:go_router/go_router.dart';

import 'package:realstatemanager/confg/logging_config.dart';
import 'package:realstatemanager/domain/models/models.dart';
import 'package:realstatemanager/presentation/providers/auth_provider.dart';
import 'package:realstatemanager/presentation/providers/db_provider.dart';
import 'package:realstatemanager/presentation/controllers/controllers.dart';
import 'package:realstatemanager/presentation/widgets/widgets.dart';
import 'package:realstatemanager/presentation/widgets/missing_user_type_dialog.dart';

// Home screen that allows users to view their incidents
// Provides a list of incidents and a floating action button to report an incident
class HomeScreen extends ConsumerStatefulWidget {
  static const String name = 'home_screen';

  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  static final Logger _logger = LoggingConfig.getLogger('HomeScreen');
  
  // Variable to store the user data from the database
  Map<String, dynamic>? _dbUserData;
  
  // Flag to avoid multiple simultaneous loads
  bool _isLoading = false;
  
  // Flag to avoid multiple automatic logouts
  bool _isLoggingOut = false;
  
  @override
  void initState() {
    super.initState();
    _loadUserIncidents();
  }

  // Load the user incidents
  Future<void> _loadUserIncidents() async {
    // Avoid multiple simultaneous loads
    if (_isLoading || _isLoggingOut) return;
    _isLoading = true;

    try {
      // Get the current user
      final currentUser = await ref.read(getCurrentUserProvider.future);
      final userId = currentUser['id'];
      
      // First check if the user exists in the database
      Map<String, dynamic>? userData;
      try {
        userData = await ref.read(getUserByIdProvider(userId).future);
        _logger.info('User document found in database');
      } catch (error) {
        if (error.toString().contains('Document with the requested ID could not be found')) {
          _logger.warning('User document not found in database');
          
          // Instead of creating automatically, show error and do logout
          await _handleMissingUserError(userId);
          return;
        } else {
          rethrow;
        }
      }
      
      // Store the data to use in the build
      if (mounted) {
        setState(() {
          _dbUserData = userData;
        });
      }

      // Only load incidents if the user is an owner
      if (userData!['userType'] == 'owner') {
        // Load the incidents of the owner
        await ref.read(incidentControllerProvider.notifier).loadIncidentsByOwner(userId);
      }
    } catch (error) {
      if (kDebugMode) {
      _logger.severe('Error loading user incidents: $error');
      }
      
      // If there is an authorization error, try automatic logout
      if (error.toString().contains('not authorized to perform the requested action')) {
        if (mounted && !_isLoggingOut) {
      _logger.info('Authorization error detected, performing automatic logout...');
          _handleAutomaticLogout();
        }
      }
    } finally {
      _isLoading = false;
    }
  }

  // Handle the case when the user does not exist in the database
  Future<void> _handleMissingUserError(String userId) async {
    _logger.warning('User document not found in database for userId: $userId');
    
    if (!mounted) return;
    
    try {
      // Show dialog to select the user type
      final userType = await MissingUserTypeDialog.show(context);
      
      if (userType == null) {
        // User cancelled the dialog, do logout
        await _handleAutomaticLogout();
        return;
      }
      
      // Create the user document using the use case
      await ref.read(createMissingUserDocumentUseCaseProvider).call(
        userId: userId,
        userType: userType,
      );
      
      _logger.info('Missing user document created successfully');
      
      // Show success message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Tu cuenta ha sido configurada correctamente.'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 3),
          ),
        );
      }
      
      // Reload the user data
      await _loadUserIncidents();
      
    } catch (error) {
      _logger.severe('Error creating missing user document: $error');
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Error al configurar tu cuenta: $error. '
              'Por favor, contacta al administrador.',
            ),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );
      }
      
      // Hacer logout en caso de error
      await _handleAutomaticLogout();
    }
  }

  Future<void> _handleLogout() async {
    // Avoid multiple simultaneous logouts
    if (_isLoggingOut) return;
    _isLoggingOut = true;

    _logger.info('=== MANUAL LOGOUT STARTED ===');
    
    try {
      // Clear the local data first
      if (mounted) {
        setState(() {
          _dbUserData = null;
        });
      }
      
      // Clear the incident controller state
      ref.read(incidentControllerProvider.notifier).clearIncidents();
      
      // Invalidate providers related to the user and their data (simplified)
      ref.invalidate(getCurrentUserProvider);
      ref.invalidate(getUserByIdProvider);
      ref.invalidate(incidentControllerProvider);
      ref.invalidate(profileControllerProvider);
      // If you see old data after login, add the other providers again
      
      // Complete and explicit logout in Appwrite
      await ref.read(authRepositoryProvider).logout();
      
      _logger.info('Manual logout completed successfully');
      
      if (mounted) {
        // Go to login and clear the navigation stack
        context.go('/login');
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Sesión cerrada correctamente'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      _logger.warning('Error during manual logout: $e');
      
      if (mounted) {
        // Even if there is an error, go to login to avoid inconsistent states
        context.go('/login');
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Sesión cerrada (con advertencias)'),
            backgroundColor: Colors.orange,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } finally {
    _logger.info('=== MANUAL LOGOUT FINISHED ===');
    }
  }

  Future<void> _handleAutomaticLogout() async {
    // Avoid multiple simultaneous logouts
    if (_isLoggingOut) return;
    _isLoggingOut = true;

    _logger.info('=== AUTOMATIC LOGOUT STARTED ===');
    
    try {
      // Clear local states
      if (mounted) {
        setState(() {
          _dbUserData = null;
        });
      }
      
      ref.read(incidentControllerProvider.notifier).clearIncidents();
      
      // Invalidate providers related to the user and their data
      ref.invalidate(getCurrentUserProvider);
      ref.invalidate(getUserByIdProvider);
      ref.invalidate(getOwnerByIdProvider);
      ref.invalidate(getCompanyByIdProvider);
      ref.invalidate(getOperatorByIdProvider);
      ref.invalidate(incidentControllerProvider);
      ref.invalidate(profileControllerProvider);
      // If you have more providers related to user data, add them here
      
      // Complete and explicit logout
      await ref.read(authRepositoryProvider).logout();
      
      _logger.info('Automatic logout completed successfully');
    } catch (e) {
      _logger.warning('Error during automatic logout: $e');
    }
    
    if (mounted) {
      context.go('/login');
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Sesión expirada. Por favor, inicia sesión nuevamente.'),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 3),
        ),
      );
    }
    
    _logger.info('=== AUTOMATIC LOGOUT FINISHED ===');
  }

  @override
  Widget build(BuildContext context) {
    final userAsyncValue = ref.watch(getCurrentUserProvider);
    final incidentState = ref.watch(incidentControllerProvider);

    return Scaffold(
      appBar: CustomAppbar(
        title: userAsyncValue.when(
          data: (userData) {
            if (userData.isEmpty) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                context.go('/login');
              });
              return '';
            }
            return 'Bienvenido/a: ${userData['name'] ?? 'Usuario'}';
          },
          loading: () => 'Cargando...',
          error: (_, __) => 'Error',
        ),
        actions: [
          IconButton(
            onPressed: () => context.push('/add-apartment'),
            icon: const Icon(Icons.apartment),
            tooltip: 'Añadir Apartamento',
          ),
          IconButton(
            onPressed: _handleLogout,
            icon: const Icon(Icons.logout),
            tooltip: 'Cerrar Sesión',
          ),
        ],
      ),

      body: userAsyncValue.when(
        data: (userData) {
          if (userData.isEmpty) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              context.go('/login');
            });
            return const SizedBox.shrink();
          }
          return _buildBody(incidentState);
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => const Center(child: Text('Error al cargar usuario')),
      ),
      
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/incident-form'),
        tooltip: 'Reportar Incidencia',
        child: const Icon(Icons.add),
      ),

      bottomNavigationBar: const CustomNavigationBar(),
    );
  }

  Widget _buildBody(IncidentControllerState incidentState) {
    // If we still don't have the user data from the database, show loading
    if (_dbUserData == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return _buildIncidentsList(_dbUserData!, incidentState);
  }

  Widget _buildIncidentsList(Map<String, dynamic> userData, IncidentControllerState incidentState) {
    if (kDebugMode) {
    _logger.info('Building incidents list for user type: ${userData['userType']}');
    }

    // Only show incidents if the user is an owner
    if (userData['userType'] != 'owner') {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.info, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            Text(
              'Las incidencias solo están disponibles para propietarios',
              style: const TextStyle(fontSize: 16, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Tu tipo de usuario: ${userData['userType']}',
              style: const TextStyle(fontSize: 14, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    if (incidentState.isLoadingIncidents) {
      return const Center(child: CircularProgressIndicator());
    }

    if (incidentState.errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text('Error: ${incidentState.errorMessage}'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadUserIncidents,
              child: const Text('Reintentar'),
            ),
          ],
        ),
      );
    }

    if (incidentState.incidents.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.assignment_outlined, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'No tienes incidencias registradas',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadUserIncidents,
      child: _IncidentListView(incidents: incidentState.incidents),
    );
  }
}

class _IncidentListView extends ConsumerWidget {
  const _IncidentListView({required this.incidents});

  final List<Incident> incidents;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListView.builder(
      itemCount: incidents.length,
      itemBuilder: (context, index) {
        final incident = incidents[index];
        
        return FutureBuilder<Apartment>(
          future: ref.read(dbRepositoryProvider).getApartmentById(incident.apartmentId),
          builder: (context, snapshot) {
            final apartmentName = snapshot.hasData 
                ? snapshot.data!.nickname 
                : 'Cargando...';
            
            return _IncidentCard(
              incident: incident,
              apartmentName: apartmentName,
              onTap: () => _navigateToIncidentDetail(context, incident, apartmentName),
            );
          },
        );
      },
    );
  }

  void _navigateToIncidentDetail(BuildContext context, Incident incident, String apartmentName) {
    context.push(
      '/incident-detail',
      extra: {
        'incident': incident,
        'apartmentName': apartmentName,
      },
    );
  }
}

// Incident card that displays the incident details
// Provides a list tile with the incident details
class _IncidentCard extends StatelessWidget {
  const _IncidentCard({
    required this.incident,
    required this.apartmentName,
    required this.onTap,
  });

  final Incident incident;
  final String apartmentName;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final statusColor = _getStatusColor(incident.state);
    final statusText = _getStatusText(incident.state);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 3,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: statusColor,
          child: Icon(
            _getStatusIcon(incident.state),
            color: Colors.white,
          ),
        ),
        title: Text(apartmentName),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              incident.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              'Estado: $statusText',
              style: TextStyle(color: statusColor, fontWeight: FontWeight.w500),
            ),
            Text(
              'Fecha: ${_formatDate(incident.reportDate)}',
              style: const TextStyle(fontSize: 12),
            ),
            // Show photo indicator if incident has photos
            if (incident.imageID.isNotEmpty) ...[
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(
                    Icons.photo_camera,
                    size: 14,
                    color: Colors.blue,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${incident.imageID.length} foto${incident.imageID.length != 1 ? 's' : ''}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.blue,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }

  // Get the color of the incident status
  Color _getStatusColor(IncidentState state) {
    switch (state) {
      case IncidentState.todo:
        return Colors.orange;
      case IncidentState.inProgress:
        return Colors.blue;
      case IncidentState.done:
        return Colors.green;
    }
  }

  // Get the text of the incident status
  String _getStatusText(IncidentState state) {
    switch (state) {
      case IncidentState.todo:
        return 'Por hacer';
      case IncidentState.inProgress:
        return 'En progreso';
      case IncidentState.done:
        return 'Resuelto';
    }
  }

  // Get the icon of the incident status
  IconData _getStatusIcon(IncidentState state) {
    switch (state) {
      case IncidentState.todo:
        return Icons.assignment_outlined;
      case IncidentState.inProgress:
        return Icons.construction;
      case IncidentState.done:
        return Icons.check_circle_outline;
    }
  }

  // Format the date of the incident
  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}

