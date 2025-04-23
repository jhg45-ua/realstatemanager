import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:realstatemanager/mock_db.dart';
import 'package:realstatemanager/presentation/widgets/widgets.dart';

class HomeScreen extends StatelessWidget {
  static String userTest = mockUsers[2].nombre; // Cambia según quién se loguea
  static const String name = 'home_screen';

  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Encuentra el usuario actual basado en userTest (nombre)
    final currentUser = mockUsers.firstWhere((u) => u.nombre == userTest, orElse: () => mockUsers[0]);

    // Filtra las incidencias por el reportadoPorId del usuario
    final userIncidents = mockIncidents.where((i) => i.reportadoPorId == currentUser.userId).toList();

    return Scaffold(
      appBar: CustomAppbar(
        title: 'Bienvenido/a: ${currentUser.nombre}',
        actions: [
          IconButton(
            onPressed: () {
              context.go('/login');
            },
            icon: Icon(Icons.logout),
            tooltip: 'Cerrar Sesión',
          ),
        ],
      ),
      body: userIncidents.isEmpty
          ? Center(child: Text('No tienes incidencias registradas'))
          : ListView.builder(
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

                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  elevation: 3,
                  child: ListTile(
                    title: Text(apartment.apodo),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(incident.descripcion),
                        SizedBox(height: 4),
                        Text('Estado: ${incident.estado}', style: TextStyle(color: estadoColor)),
                        Text('Fecha: ${incident.fechaReporte.toLocal().toString().split(' ')[0]}'),
                      ],
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {},
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.add),
        onPressed: () {},
      ),
      bottomNavigationBar: CustomNavigationBar(),
    );
  }
}
