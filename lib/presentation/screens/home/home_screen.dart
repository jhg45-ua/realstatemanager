import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:go_router/go_router.dart';

import 'package:realstatemanager/confg/example_data/mock_db.dart';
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
  @override
  void initState() {
    super.initState();
    // Primero obtenemos el usuario actual para tener su ID
    ref.read(getCurrentUserProvider.future).then((currentUser) {
      final userId = currentUser['id'];
      // Luego usamos ese ID para obtener los datos completos de la base de datos
      ref.read(getUserByIdProvider(userId).future).then((userData) {
        if (kDebugMode) {
          print('DEBUG - Datos del usuario desde la base de datos:');
          print('Document ID: ${userData['\$id']}'); // ID del documento en Appwrite
          print('Nombre: ${userData['name']}');
          print('Email: ${userData['email']}');
          print('Tipo de usuario: ${userData['userType']}');
          print('Fecha de creación: ${userData['creationDate']}');
          print('Fecha de actualización: ${userData['updateDate']}');

          // Si el usuario es propietario, obtenemos sus datos específicos
          if (userData['userType'] == 'owner') {
            // Usamos el ID específico del propietario
            ref.read(getOwnerByIdProvider(userId).future).then((ownerData) {
              if (kDebugMode) {
                print('\nDEBUG - Datos específicos del propietario:');
                print('Document ID: ${ownerData['\$id']}');
                print('Dirección: ${ownerData['address']}');
                print('Teléfono: ${ownerData['phone']}');
              }
            }).catchError((error) {
              if (kDebugMode) {
                print('DEBUG - Error al obtener datos del propietario: $error');
              }
            });
          }
          // Si el usuario es compañía, obtenemos sus datos específicos
          else if (userData['userType'] == 'company') {
            // Usamos el ID específico de la compañía
            ref.read(getCompanyByIdProvider(userId).future).then((companyData) {
              if (kDebugMode) {
                print('\nDEBUG - Datos específicos de la compañía:');
                print('Document ID: ${companyData['\$id']}');
                print('Nombre de la compañía: ${companyData['companyName']}');
                print('Dirección: ${companyData['address']}');
                print('Teléfono: ${companyData['phone']}');
              }
            }).catchError((error) {
              if (kDebugMode) {
                print('DEBUG - Error al obtener datos de la compañía: $error');
              }
            });
          }
          // Si el usuario es operador, obtenemos sus datos específicos
          else if (userData['userType'] == 'operator') {
            // Usamos el ID específico del operador
            ref.read(getOperatorByIdProvider(userId).future).then((operatorData) {
              if (kDebugMode) {
                print('\nDEBUG - Datos específicos del operador:');
                print('Document ID: ${operatorData['\$id']}');
                print('ID de usuario: ${operatorData['userId']}');
                print('ID de compañía: ${operatorData['companyId']}');
                print('Teléfono: ${operatorData['phone']}');
              }
            }).catchError((error) {
              if (kDebugMode) {
                print('DEBUG - Error al obtener datos del operador: $error');
              }
            });
          }
        }
      }).catchError((error) {
        if (kDebugMode) {
          print('DEBUG - Error al obtener datos del usuario de la base de datos: $error');
        }
      });
    }).catchError((error) {
      if (kDebugMode) {
        print('DEBUG - Error al obtener el usuario actual: $error');
      }
    });
  }

  Future<void> _handleLogout() async {
    if (!mounted) return;

    try {
      await ref.read(logoutUserProvider.future);
      
      if (!mounted) return;
      context.go('/login');
    } catch (e) {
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

