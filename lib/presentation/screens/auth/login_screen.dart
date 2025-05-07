import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:go_router/go_router.dart';
import 'package:icons_plus/icons_plus.dart';

import 'package:realstatemanager/presentation/providers/providers.dart';
import 'package:realstatemanager/presentation/widgets/widgets.dart';

class LoginScreen extends ConsumerStatefulWidget {
  static const String name = 'login_screen';
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenView();
}

class _LoginScreenView extends ConsumerState<LoginScreen> {

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = ref.watch(themeNotifierProvider).isDarkMode;
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            onPressed: (){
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
              const Image(image: AssetImage('assets/images/logo-color-fixflats-light.png'), width: double.infinity,),
              // const Image(image: AssetImage('assets/images/PANTALLA-APP.png'), height: 300, width: 300,),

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

              // Login button
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  ElevatedButton(
                    onPressed: () async {
                      final inputEmail = _emailController.text.trim();
                      final inputPasswd = _passwordController.text.trim();
                  
                      if (inputEmail.isNotEmpty && inputPasswd.isNotEmpty) {
                        final params = LoginParams(
                          email: inputEmail, 
                          password: inputPasswd
                        );

                        if (kDebugMode) {
                          print('Login con email: $inputEmail, contraseña: $inputPasswd');
                        }

                        try {
                          final message = await ref.read(loginUserProvider(params).future);

                          if (!mounted) return;
                          showCustomSnackbar(context, message);

                          // Ir a la HomeScreen
                          context.go('/home');
                        } catch (error) {
                          if (!mounted) return;
                          showCustomSnackbar(context, error.toString());
                        }
                      } else {
                        showCustomSnackbar(context, 'Completa todos los campos');
                      }
                    },
                    child: const Text('Iniciar Sesión'),
                  ),
                  const SizedBox(width: 70,),
                  ElevatedButton(
                    onPressed: () {
                      if (!mounted) return;
                      context.push('/signup');
                    }, 
                    child: Text('Registrarse')
                  ),
                ],
              ),

              const SizedBox(height: 20),
              
              const Text('O inicia sesión con'),
              
              const SizedBox(height: 20),

              ElevatedButton.icon(
                onPressed: () async {
                  try {
                    // Mostrar indicador de carga
                    showDialog(
                      context: context,
                      barrierDismissible: false,
                      builder: (context) => const Center(
                        child: CircularProgressIndicator(),
                      ),
                    );

                    final message = await ref.read(loginWithGoogleProvider.future);
                    
                    // Cerrar el indicador de carga
                    if (!mounted) return;
                    Navigator.of(context).pop();
                    
                    // Mostrar mensaje de éxito
                    showCustomSnackbar(context, message);
                    
                    // Redirigir a home
                    if (!mounted) return;
                    context.go('/home');
                  } catch (error) {
                    // Cerrar el indicador de carga si está abierto
                    if (mounted && Navigator.canPop(context)) {
                      Navigator.of(context).pop();
                    }
                    
                    if (!mounted) return;
                    
                    // Mostrar mensaje de error más descriptivo
                    String errorMessage = 'Error al iniciar sesión con Google';
                    if (error.toString().contains('network connection was lost')) {
                      errorMessage = 'Error de conexión. Por favor, verifica tu conexión a internet y los permisos de red de la aplicación.';
                    } else if (error.toString().contains('permission denied')) {
                      errorMessage = 'Permiso denegado. Por favor, verifica los permisos de red en la configuración de tu dispositivo.';
                    }
                    
                    showCustomSnackbar(context, errorMessage);
                  }
                },
                icon: Brand(Brands.google),
                // icon: Image.network(
                //   'https://www.google.com/favicon.ico',
                //   height: 24,
                // ),
                label: const Text('Continuar con Google'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.black,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
