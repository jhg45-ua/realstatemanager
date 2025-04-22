import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:realstatemanager/presentation/widgets/widgets.dart';

class HomeScreen extends StatelessWidget {
  static const String userTest = 'user123';
  static const String name = 'home_screen';

  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppbar(
        title: 'Bienvenido: $userTest',
        actions: [
          IconButton(onPressed: (){context.go('/login');}, icon: Icon(Icons.logout), tooltip: 'Cerrar Sesión',),
        ],
      ),
      body: Placeholder(),

      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.add),
        onPressed: (){}
      ),

      bottomNavigationBar: CustomNavigationBar(),

    );
  }
}
