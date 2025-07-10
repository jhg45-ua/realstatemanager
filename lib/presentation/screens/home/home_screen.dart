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

class HomeScreen extends ConsumerStatefulWidget {
  static const String name = 'home_screen';

  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  static final Logger _logger = LoggingConfig.getLogger('HomeScreen');
  
  // Variable para almacenar los datos del usuario de la base de datos
  Map<String, dynamic>? _dbUserData;
  
  // Flag para evitar múltiples cargas simultáneas
  bool _isLoading = false;
  
  // Flag para evitar múltiples logouts automáticos
  bool _isLoggingOut = false;
  
  @override
  void initState() {
    super.initState();
    _loadUserIncidents();
  }

  Future<void> _loadUserIncidents() async {
    // Evitar múltiples cargas simultáneas
    if (_isLoading || _isLoggingOut) return;
    _isLoading = true;

    try {
      // Obtener el usuario actual
      final currentUser = await ref.read(getCurrentUserProvider.future);
      final userId = currentUser['id'];
      
      // Obtener los datos completos del usuario de la base de datos
      final userData = await ref.read(getUserByIdProvider(userId).future);
      
      // Almacenar los datos para usarlos en el build
      if (mounted) {
        setState(() {
          _dbUserData = userData;
        });
      }

      // Solo cargar incidencias si el usuario es propietario
      if (userData['userType'] == 'owner') {
        // Cargar las incidencias del propietario
        await ref.read(incidentControllerProvider.notifier).loadIncidentsByOwner(userId);
      }
    } catch (error) {
      if (kDebugMode) {
        _logger.severe('Error loading user incidents: $error');
      }
      
      // Si hay error de autorización, intentar logout automático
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

  Future<void> _handleLogout() async {
    // Evitar múltiples logouts simultáneos
    if (_isLoggingOut) return;
    _isLoggingOut = true;

    _logger.info('=== MANUAL LOGOUT STARTED ===');
    
    try {
      // Limpiar los datos locales primero
      if (mounted) {
        setState(() {
          _dbUserData = null;
        });
      }
      
      // Limpiar el estado del controlador de incidencias
      ref.read(incidentControllerProvider.notifier).clearIncidents();
      
      // Hacer logout completo y explícito en Appwrite
      await ref.read(authRepositoryProvider).logout();
      
      _logger.info('Manual logout completed successfully');
      
      if (mounted) {
        // Ir a login y limpiar el stack de navegación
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
        // Incluso si hay error, ir a login para evitar estados inconsistentes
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
    // Evitar múltiples logouts simultáneos
    if (_isLoggingOut) return;
    _isLoggingOut = true;

    _logger.info('=== AUTOMATIC LOGOUT STARTED ===');
    
    try {
      // Limpiar estados locales
      if (mounted) {
        setState(() {
          _dbUserData = null;
        });
      }
      
      ref.read(incidentControllerProvider.notifier).clearIncidents();
      
      // Logout completo y explícito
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
          data: (userData) => 'Bienvenido/a: ${userData['name'] ?? 'Usuario'}',
          loading: () => 'Cargando...',
          error: (_, __) => 'Error',
        ),
        actions: [
          IconButton(
            onPressed: () => context.push('/incident-list'),
            icon: const Icon(Icons.list),
            tooltip: 'Lista de Incidencias',
          ),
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

      body: _buildBody(incidentState),
      
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/incidents'),
        tooltip: 'Reportar Incidencia',
        child: const Icon(Icons.add),
      ),

      bottomNavigationBar: const CustomNavigationBar(),
    );
  }

  Widget _buildBody(IncidentControllerState incidentState) {
    // Si aún no tenemos los datos del usuario de la base de datos, mostrar loading
    if (_dbUserData == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return _buildIncidentsList(_dbUserData!, incidentState);
  }

  Widget _buildIncidentsList(Map<String, dynamic> userData, IncidentControllerState incidentState) {
    if (kDebugMode) {
      _logger.info('Building incidents list for user type: ${userData['userType']}');
    }

    // Solo mostrar incidencias si el usuario es propietario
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
              onTap: () => _showIncidentDetail(context, incident, apartmentName),
            );
          },
        );
      },
    );
  }

  void _showIncidentDetail(BuildContext context, Incident incident, String apartmentName) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Detalle de Incidencia'),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildDetailRow('Apartamento:', apartmentName),
                _buildDetailRow('Descripción:', incident.description),
                _buildDetailRow('Estado:', _getStatusText(incident.state)),
                _buildDetailRow('Fecha de reporte:', _formatDate(incident.reportDate)),
                if (incident.resolveDate != null)
                  _buildDetailRow('Fecha de resolución:', _formatDate(incident.resolveDate!)),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cerrar'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: Text(value),
          ),
        ],
      ),
    );
  }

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

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }
}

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
          ],
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }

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

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}

