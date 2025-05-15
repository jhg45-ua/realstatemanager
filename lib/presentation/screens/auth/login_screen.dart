import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:go_router/go_router.dart';
import 'package:icons_plus/icons_plus.dart';

import 'package:realstatemanager/presentation/providers/providers.dart';
import 'package:realstatemanager/presentation/widgets/widgets.dart';
import 'package:realstatemanager/domain/models/models.dart';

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

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  /// Muestra un diálogo para seleccionar el tipo de usuario
  Future<UserType?> _showUserTypeSelectionDialog() async {
    return showDialog<UserType>(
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
  }

  /// Maneja el proceso de inicio de sesión con Google.
  /// Muestra un indicador de carga durante el proceso y maneja los errores
  /// que puedan surgir durante la autenticación.
  /// Solo muestra el diálogo de selección de tipo de usuario si es la primera vez que el usuario inicia sesión.
  Future<void> _handleGoogleSignIn() async {
    if (!mounted) return;
    
    // Mostrar indicador de carga
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(),
      ),
    );

    try {
      // Guardar la hora antes de iniciar la autenticación
      final beforeAuth = DateTime.now();
      
      // Iniciar sesión con Google sin tipo de usuario inicialmente
      final result = await ref.read(loginWithGoogleProvider('').future);
      
      // Cerrar el indicador de carga
      if (!mounted) return;
      Navigator.of(context).pop();
      
      // Obtener información del usuario actual
      final userData = await ref.read(getCurrentUserProvider.future);
      
      // Usar el provider isNewUser para determinar si es un usuario nuevo
      final isNewUserParams = IsNewUserParams(
        userCreatedAt: userData['createdAt'] ?? DateTime.now().toIso8601String(),
        beforeAuthTime: beforeAuth,
      );
      final isNewUser = await ref.read(isNewUserProvider(isNewUserParams).future);
      
      String userType = '';
      
      // Si es un nuevo usuario, mostrar diálogo para seleccionar tipo
      if (isNewUser) {
        final selectedUserType = await _showUserTypeSelectionDialog();
        
        // Si el usuario cancela la selección, no continuar
        if (selectedUserType == null || !mounted) return;
        
        userType = selectedUserType.name;
        
        // Actualizar el tipo de usuario
        await ref.read(loginWithGoogleProvider(userType).future);
        
        // Obtener información del usuario después de iniciar sesión
        final updatedUserData = await ref.read(getCurrentUserProvider.future);
        
        // Añadir etiqueta según el tipo de usuario seleccionado
        final labelParams = UpdateUserLabelsParams(
          userId: updatedUserData['id'],
          labels: [userType],
        );
        await ref.read(updateUserLabelsProvider(labelParams).future);
        
        // Guardar en la base de datos personalizada
        final newUser = User(
          userId: updatedUserData['id'],
          // Usar la parte antes del @ como nombre de usuario
          name: updatedUserData['email'].split('@')[0],
          email: updatedUserData['email'],
          password: '',
          userType: selectedUserType,
          creationDate: DateTime.now(),
          updateDate: DateTime.now(),
        );
        await ref.read(addUserDbProvider(newUser).future);
      }
      
      // Mostrar mensaje de éxito
      showCustomSnackbar(context, result['message']);
      
      // Redirigir a home
      if (!mounted) return;
      context.go('/home');
      
    } catch (error) {
      if (!mounted) return;
      
      // Cerrar el indicador de carga si está abierto
      if (Navigator.canPop(context)) {
        Navigator.of(context).pop();
      }
      
      // Mostrar mensaje de error más descriptivo
      String errorMessage = 'Error al iniciar sesión con Google';
      if (error.toString().contains('network connection was lost')) {
        errorMessage = 'Error de conexión. Por favor, verifica tu conexión a internet y los permisos de red de la aplicación.';
      } else if (error.toString().contains('permission denied')) {
        errorMessage = 'Permiso denegado. Por favor, verifica los permisos de red en la configuración de tu dispositivo.';
      }
      
      showCustomSnackbar(context, errorMessage);
    }
  }

  Future<void> _handleEmailLogin() async {
    if (!mounted) return;

    final inputEmail = _emailController.text.trim();
    final inputPasswd = _passwordController.text.trim();

    if (inputEmail.isEmpty || inputPasswd.isEmpty) {
      showCustomSnackbar(context, 'Completa todos los campos');
      return;
    }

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
      context.go('/home');
      
    } catch (error) {
      if (!mounted) return;
      
      if (error.toString().contains('email_not_verified')) {
        showCustomSnackbar(context, 'Se ha reenviado un correo de verificación a tu email. Por favor, verifica tu cuenta antes de iniciar sesión., Vuelve a pulsar el botón de iniciar sesión cuando lo hayas verificado.');
      } else {
        showCustomSnackbar(context, error.toString());
      }
    }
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
                    onPressed: _handleEmailLogin,
                    child: const Text('Iniciar Sesión'),
                  ),
                  const SizedBox(width: 70,),
                  ElevatedButton(
                    onPressed: () {
                      context.push('/signup');
                    }, 
                    child: const Text('Registrarse')
                  ),
                ],
              ),

              const SizedBox(height: 20),
              
              const Text('O inicia sesión con'),
              
              const SizedBox(height: 20),

              ElevatedButton.icon(
                onPressed: _handleGoogleSignIn,
                icon: Brand(Brands.google),
                label: const Text('Iniciar sesión con Google'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
