import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:logging/logging.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:go_router/go_router.dart';

import 'package:realstatemanager/confg/example_data/mock_db.dart';
import 'package:realstatemanager/confg/logging_config.dart';
import 'package:realstatemanager/presentation/providers/auth_provider.dart';
import 'package:realstatemanager/presentation/providers/db_provider.dart';
import 'package:realstatemanager/presentation/widgets/widgets.dart';

class HomeScreen extends ConsumerStatefulWidget {
  static String userTest = mockUsers[2].nombre; // Cambia según quién se loguea
  static const String name = 'home_screen';

  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  static final Logger _logger = LoggingConfig.getLogger('HomeScreen');
  
  @override
  void initState() {
    super.initState();
    // Primero obtenemos el usuario actual para tener su ID
    ref.read(getCurrentUserProvider.future).then((currentUser) {
      final userId = currentUser['id'];
      // Luego usamos ese ID para obtener los datos completos de la base de datos
      ref.read(getUserByIdProvider(userId).future).then((userData) {
        if (kDebugMode) {
          _logger.info('Complete user object from database:');
          _logger.fine('User data: $userData');

          // Si el usuario es propietario, obtenemos sus datos específicos
          if (userData['userType'] == 'owner') {
            // Usamos el ID específico del propietario
            ref.read(getOwnerByIdProvider(userId).future).then((ownerData) {
              if (kDebugMode) {
                _logger.info('Complete owner object:');
                _logger.fine('Owner data: $ownerData');
              }
            }).catchError((error) {
              if (kDebugMode) {
                _logger.warning('Error getting owner data: $error');
              }
            });
          }
          // Si el usuario es compañía, obtenemos sus datos específicos
          else if (userData['userType'] == 'company') {
            // Usamos el ID específico de la compañía
            ref.read(getCompanyByIdProvider(userId).future).then((companyData) {
              if (kDebugMode) {
                _logger.info('Complete company object:');
                _logger.fine('Company data: $companyData');
              }
            }).catchError((error) {
              if (kDebugMode) {
                _logger.warning('Error getting company data: $error');
              }
            });
          }
          // Si el usuario es operador, obtenemos sus datos específicos
          else if (userData['userType'] == 'operator') {
            // Usamos el ID específico del operador
            ref.read(getOperatorByIdProvider(userId).future).then((operatorData) {
              if (kDebugMode) {
                _logger.info('Complete operator object:');
                _logger.fine('Operator data: $operatorData');
              }
            }).catchError((error) {
              if (kDebugMode) {
                _logger.warning('Error getting operator data: $error');
              }
            });
          }
        }
      }).catchError((error) {
        if (kDebugMode) {
          _logger.warning('Error getting user data from database: $error');
        }
      });
    }).catchError((error) {
      if (kDebugMode) {
        _logger.warning('Error getting current user: $error');
      }
    });
  }

  Future<void> _handleLogout() async {
    if (!mounted) return;

    try {
      // Obtener información del usuario antes de cerrar sesión
      final currentUser = await ref.read(getCurrentUserProvider.future);
      final userName = currentUser['name'] ?? 'Usuario desconocido';
      final userEmail = currentUser['email'] ?? 'Email desconocido';
      
      if (kDebugMode) {
        _logger.info('Logging out account: $userName ($userEmail)');
      }
      
      await ref.read(logoutUserProvider.future);
      
      // Limpiar cache de todos los providers de datos de usuario
      ref.invalidate(getCurrentUserProvider);
      ref.invalidate(getUserByIdProvider);
      ref.invalidate(getOwnerByIdProvider);
      ref.invalidate(getCompanyByIdProvider);
      ref.invalidate(getOperatorByIdProvider);
      
      if (kDebugMode) {
        _logger.info('Session closed successfully for: $userName');
      }
      
      if (!mounted) return;
      context.go('/login');
    } catch (e) {
      if (kDebugMode) {
        _logger.severe('Error logging out: $e');
      }
      if (!mounted) return;
      showCustomSnackbar(context, e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    // Encuentra el usuario actual basado en userTest (nombre)
    final currentUser = mockUsers.firstWhere((u) => u.nombre == HomeScreen.userTest, orElse: () => mockUsers[0]);
    // Filtra las incidencias por el reportadoPorId del usuario
    final userMockIncidents = mockMockIncidents.where((i) => i.reportadoPorId == currentUser.userId).toList();

    return Scaffold(
      appBar: CustomAppbar(
        title: 'Bienvenido/a: ${currentUser.nombre}',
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

      body: userMockIncidents.isEmpty
          ? const Center(child: Text('No tienes incidencias registradas'))
          : _MockIncidentView(userMockIncidents: userMockIncidents),
      
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/incidents'),
        child: Icon(Icons.add),
      ),

      bottomNavigationBar: const CustomNavigationBar(),
    );
  }
}

class _MockIncidentView extends StatelessWidget {
  const _MockIncidentView({
    required this.userMockIncidents,
  });

  final List<MockIncident> userMockIncidents;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
        itemCount: userMockIncidents.length,
        itemBuilder: (context, index) {
          final mockIncident = userMockIncidents[index];
    
          final apartment = mockMockApartments.firstWhere(
            (a) => a.pisoId == mockIncident.pisoId,
            orElse: () => MockApartment(
              pisoId: -1, // Valor que sabes que no existe
              propietarioId: -1,
              apodo: 'Not in DB',
              direccion: 'Not in DB',
              tipoAlquiler: 'Not in DB',
            ), // O puedes usar null si prefieres
          );
    
          final estadoColor = {
            'pendiente': Colors.orange,
            'trabajando': Colors.blue,
            'resuelto': Colors.green,
          }[mockIncident.estado] ?? Colors.grey;
          
          // Widget view
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            elevation: 3,
            child: ListTile(
              title: Text(apartment.apodo),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(mockIncident.descripcion),
                  const SizedBox(height: 4),
                  Text('Estado: ${mockIncident.estado}', style: TextStyle(color: estadoColor)),
                  Text('Fecha: ${mockIncident.fechaReporte.toLocal().toString().split(' ')[0]}'),
                ],
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {},
            ),
          );
        },
      );
  }
}

