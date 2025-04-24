import 'package:appwrite/appwrite.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:go_router/go_router.dart';

import 'package:realstatemanager/presentation/providers/providers.dart';

class SignupScreen extends ConsumerStatefulWidget {
  static const String name = 'signup_screen';
  const SignupScreen({super.key});

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenView();
}

enum UserType { propietario, empresa }

class _SignupScreenView extends ConsumerState<SignupScreen> {

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  UserType? _selectedUserType;

  // Cambia la opcion seleccionada o deselecciona si ya lo esta
  void _onUserTypeChanged(UserType value) {
    setState(() {
      _selectedUserType = (_selectedUserType == value) ? null : value;
    });
  }

  void showCustomSnackbar(BuildContext context) {
    ScaffoldMessenger.of(context).clearSnackBars();

    final snackbar = SnackBar(
      content: Text('Completa todos los campos'),
      action: SnackBarAction(label: 'Ok!', onPressed: (){}),
      duration: const Duration(seconds: 2),
    );

    ScaffoldMessenger.of(context).showSnackBar(snackbar);
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = ref.watch(themeNotifierProvider).isDarkMode;
    return Scaffold(

      appBar: AppBar(
        actions: [
          IconButton(
            onPressed: (){
              // ref.read(isDarkModeProvider.notifier).update((state) => !state);
              ref.read(themeNotifierProvider.notifier).toggleDarkmode();
            }, 
            icon: Icon(isDarkMode ? Icons.dark_mode_outlined : Icons.light_mode_outlined)
          )
        ],
      ),
      
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [

              // Logo
              // const Image(image: AssetImage('assets/images/logo-color-fixflats-light.png'), width: double.infinity,),
              const Image(image: AssetImage('assets/images/PANTALLA-APP.png'), height: 250, width: 300,),

              // Debug Space
              // Container(
              //   height: 340, 
              //   width: 340, 
              //   color: Colors.blue[400],
              //   child: Center(child: Text('Logo Placeholder')),
              // ),

              const SizedBox(height: 20),

              // Email
              TextField(
                controller: _emailController,
                decoration: const InputDecoration(
                  labelText: 'Correo electrónico',
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 20),

              // Password
              TextField(
                controller: _passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Contraseña',
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 30),

              // User Type (Horizontal radio buttons with deselection)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Selecciona tipo de usuario:'),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      ChoiceChip(
                        label: const Text('Propietario'),
                        selected: _selectedUserType == UserType.propietario,
                        onSelected: (_) => _onUserTypeChanged(UserType.propietario),
                      ),
                      ChoiceChip(
                        label: const Text('Empresa'),
                        selected: _selectedUserType == UserType.empresa,
                        onSelected: (_) => _onUserTypeChanged(UserType.empresa),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Login button
              ElevatedButton(
                onPressed: () async {
                  final inputEmail = _emailController.text.trim();
                  final inputPasswd = _passwordController.text.trim();
                  final userType = _selectedUserType;

                  if (inputEmail.isNotEmpty && inputPasswd.isNotEmpty && userType != null) {
                    try {
                      final account = ref.read(accountProvider);

                      // Crear usuario en Appwrite
                      final result = await account.create(
                        userId: ID.unique(), 
                        email: inputEmail, 
                        password: inputPasswd,
                        name: userType == UserType.propietario ? 'Propietario' : 'Empresa',
                      );

                      if (kDebugMode) {
                        print('Signup con email: $inputEmail, contraseña: $inputPasswd, tipo: $userType');
                        print('Usuario creado: ${result.toMap()}');
                      }

                      if (!mounted) return;
                      // Ir a la HomeScreen
                      context.go('/home');

                    } on AppwriteException catch (err) {
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Error: ${err.message}')) // Cambiar por custom snackbar
                      );
                    }
                  } else {
                    showCustomSnackbar(context);
                  }
                },
                child: const Text('Registrarse'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
