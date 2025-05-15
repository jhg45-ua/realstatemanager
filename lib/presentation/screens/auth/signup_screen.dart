import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:go_router/go_router.dart';

import 'package:realstatemanager/presentation/providers/providers.dart';
import 'package:realstatemanager/presentation/widgets/widgets.dart';
import 'package:realstatemanager/domain/models/models.dart';
import 'package:realstatemanager/presentation/controllers/controllers.dart';

class SignupScreen extends ConsumerStatefulWidget {
  static const String name = 'signup_screen';
  const SignupScreen({super.key});

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenView();
}

class _SignupScreenView extends ConsumerState<SignupScreen> {

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    super.dispose();
    _emailController.dispose();
    _passwordController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = ref.watch(themeNotifierProvider).isDarkMode;
    
    // Observamos el estado del controlador
    final signupState = ref.watch(signupControllerProvider);
    final signupController = ref.read(signupControllerProvider.notifier);
    
    // Manejar errores cuando cambia el estado
    ref.listen(signupControllerProvider, (previous, current) {
      if (current.state == SignupState.error && current.errorMessage != null) {
        showCustomSnackbar(context, current.errorMessage!);
      } else if (current.state == SignupState.success) {
        showCustomSnackbar(context, 'Usuario registrado con éxito');
        // Navegar a home después del registro exitoso
        context.go('/home');
      }
    });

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
                        selected: signupState.selectedUserType == UserType.owner,
                        onSelected: (_) => signupController.onUserTypeChanged(UserType.owner),
                      ),
                      ChoiceChip(
                        label: const Text('Empresa'),
                        selected: signupState.selectedUserType == UserType.company,
                        onSelected: (_) => signupController.onUserTypeChanged(UserType.company),
                      ),
                      ChoiceChip(
                        label: const Text('Operario'),
                        selected: signupState.selectedUserType == UserType.operator,
                        onSelected: (_) => signupController.onUserTypeChanged(UserType.operator),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Boton de Registro
              ElevatedButton(
                onPressed: signupState.state == SignupState.loading 
                  ? null 
                  : () async {
                      final success = await signupController.handleSignup(
                        email: _emailController.text.trim(),
                        password: _passwordController.text.trim(),
                      );
                      
                      if (success) {
                        if (kDebugMode) {
                          print('Signup exitoso con email: ${_emailController.text.trim()}');
                        }
                      }
                    },
                child: signupState.state == SignupState.loading
                  ? const CircularProgressIndicator(
                    constraints: BoxConstraints(minHeight: 28, minWidth: 28),
                  )
                  : const Text('Registrarse'),
              ),

            ],
          ),
        ),
      ),
    );
  }
}