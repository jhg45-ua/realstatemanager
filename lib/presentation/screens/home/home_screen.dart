import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:go_router/go_router.dart';

import 'package:realstatemanager/confg/example_data/mock_db.dart';
import 'package:realstatemanager/presentation/providers/auth_provider.dart';
import 'package:realstatemanager/presentation/widgets/widgets.dart';

class HomeScreen extends ConsumerStatefulWidget {
  static String userTest = mockUsers[2].nombre; // Cambia según quién se loguea
  static const String name = 'home_screen';

  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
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
    final userIncidents = mockIncidents.where((i) => i.reportadoPorId == currentUser.userId).toList();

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

      body: userIncidents.isEmpty
          ? const Center(child: Text('No tienes incidencias registradas'))
          : _IncidentView(userIncidents: userIncidents),
      
      floatingActionButton: const FloatingActionButton(
        onPressed: null,
        child: Icon(Icons.add),
      ),

      bottomNavigationBar: const CustomNavigationBar(),
    );
  }
}

class _IncidentView extends StatelessWidget {
  const _IncidentView({
    required this.userIncidents,
  });

  final List<Incident> userIncidents;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
        itemCount: userIncidents.length,
        itemBuilder: (context, index) {
          final incident = userIncidents[index];
    
          final apartment = mockApartments.firstWhere(
            (a) => a.pisoId == incident.pisoId,
            orElse: () => Apartment(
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
          }[incident.estado] ?? Colors.grey;
          
          // Widget view
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            elevation: 3,
            child: ListTile(
              title: Text(apartment.apodo),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(incident.descripcion),
                  const SizedBox(height: 4),
                  Text('Estado: ${incident.estado}', style: TextStyle(color: estadoColor)),
                  Text('Fecha: ${incident.fechaReporte.toLocal().toString().split(' ')[0]}'),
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
