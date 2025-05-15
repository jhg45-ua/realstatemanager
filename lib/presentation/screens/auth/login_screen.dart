import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:go_router/go_router.dart';
import 'package:icons_plus/icons_plus.dart';

import 'package:realstatemanager/presentation/providers/providers.dart';
import 'package:realstatemanager/presentation/widgets/widgets.dart';
import 'package:realstatemanager/domain/models/models.dart';
import 'package:realstatemanager/presentation/controllers/controllers.dart';

/// Pantalla de inicio de sesión que permite a los usuarios autenticarse
/// mediante email/contraseña o Google.
class LoginScreen extends ConsumerStatefulWidget {
  static const String name = 'login_screen';
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenView();
}

class _LoginScreenView extends ConsumerState<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isGoogleLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  /// Muestra un diálogo para seleccionar el tipo de usuario
  Future<UserType?> _showUserTypeSelectionDialog(LoginController loginController) async {
    final selectedUserType = await showDialog<UserType>(
      context: context,
      barrierDismissible: false,

      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Selecciona tu tipo de usuario'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [

              const Text('Por favor, selecciona tu rol en la aplicación:'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(UserType.owner),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.home),
                    SizedBox(width: 8),
                    Text('Propietario'),
                  ],
                ),
              ),

              const SizedBox(height: 8),

              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(UserType.company),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.business),
                    SizedBox(width: 8),
                    Text('Empresa'),
                  ],
                ),
              ),

              const SizedBox(height: 8),
              ElevatedButton(

                onPressed: () => Navigator.of(context).pop(UserType.operator),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.build),
                    SizedBox(width: 8),
                    Text('Operario'),
                  ],
                ),
              ),

            ],
          ),

          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancelar'),
            ),
          ],
        );
      },
    );

    if (selectedUserType != null) {
      loginController.onUserTypeChanged(selectedUserType);
    }

    return selectedUserType;
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = ref.watch(themeNotifierProvider).isDarkMode;
    final loginState = ref.watch(loginControllerProvider);
    final loginController = ref.read(loginControllerProvider.notifier);

    // Manejar errores y éxito
    ref.listen(loginControllerProvider, (previous, current) async {
      if (current.state == LoginState.error && current.errorMessage != null) {
        setState(() { _isGoogleLoading = false; });
        showCustomSnackbar(context, current.errorMessage!);
      } else if (current.state == LoginState.success) {
        setState(() { _isGoogleLoading = false; });
        showCustomSnackbar(context, 'Inicio de sesión exitoso');
        context.go('/home');
      }
    });

    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            onPressed: () {
              ref.read(themeNotifierProvider.notifier).toggleDarkmode();
            },
            icon: Icon(isDarkMode ? Icons.dark_mode_outlined : Icons.light_mode_outlined),
          ),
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
                    onPressed: loginState.state == LoginState.loading && !_isGoogleLoading
                        ? null
                        : () async {
                            final success = await loginController.handleEmailLogin(
                              email: _emailController.text.trim(),
                              password: _passwordController.text.trim(),
                            );
                            if (success) {
                              if (kDebugMode) {
                                print('Login exitoso con email: \\${_emailController.text.trim()}');
                              }
                            }
                          },
                    child: (loginState.state == LoginState.loading && !_isGoogleLoading)
                        ? const CircularProgressIndicator(
                            constraints: BoxConstraints(minHeight: 28, minWidth: 28),
                          )
                        : const Text('Iniciar Sesión'),
                  ),
                  
                  const SizedBox(width: 70),
                  
                  ElevatedButton(
                    onPressed: () {
                      context.push('/signup');
                    },
                    child: const Text('Registrarse'),
                  ),
                ],
              ),

              const SizedBox(height: 20),
              const Text('O inicia sesión con'),
              const SizedBox(height: 20),

              ElevatedButton.icon(
                onPressed: _isGoogleLoading
                    ? null
                    : () async {
                        setState(() { _isGoogleLoading = true; });
                        await loginController.handleGoogleLoginWithFlow(
                          onSelectUserType: () => _showUserTypeSelectionDialog(loginController),
                          context: context,
                          onSuccess: (message) {
                            setState(() { _isGoogleLoading = false; });
                            showCustomSnackbar(context, message);
                            context.go('/home');
                          },
                          onError: (error) {
                            setState(() { _isGoogleLoading = false; });
                            if (error.contains('PlatformException') && error.contains('CANCELED')) {
                              showCustomSnackbar(context, 'Inicio de sesión cancelado por el usuario');
                            } else {
                              showCustomSnackbar(context, error);
                            }
                          },
                        );
                      },
                icon: _isGoogleLoading
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 1),
                      )
                    : Brand(Brands.google),
                label: const Text('Iniciar sesión con Google'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
