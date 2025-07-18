import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:flutter/material.dart';
import 'package:logging/logging.dart';

import 'package:go_router/go_router.dart';

import 'package:realstatemanager/confg/logging_config.dart';
import 'package:realstatemanager/presentation/providers/providers.dart';
import 'package:realstatemanager/presentation/widgets/widgets.dart';
import 'package:realstatemanager/presentation/controllers/controllers.dart';

// Signup screen that allows users to sign up
// Provides a form-based interface for signing up
class SignupScreen extends ConsumerStatefulWidget {
  static const String name = 'signup_screen';
  const SignupScreen({super.key});

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenView();
}

class _SignupScreenView extends ConsumerState<SignupScreen> {
  static final Logger _logger = LoggingConfig.getLogger('SignupScreen');

  // Controllers for the signup form
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();

  // Dispose the controllers
  @override
  void dispose() {
    super.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
  }

  // Build the screen
  @override
  Widget build(BuildContext context) {
    final isDarkMode = ref.watch(themeNotifierProvider).isDarkMode;
    
    // Watch the signup controller state
    final signupState = ref.watch(signupControllerProvider);
    final signupController = ref.read(signupControllerProvider.notifier);
    
    // Handle errors when the state changes
    ref.listen(signupControllerProvider, (previous, current) {
      if (current.state == SignupState.error && current.errorMessage != null) {
        showCustomSnackbar(context, current.errorMessage!);
      } else if (current.state == SignupState.success) {
        showCustomSnackbar(context, 'Usuario registrado con éxito');
        // Navigate to home after successful registration
        context.go('/home');
      }
    });

    return Scaffold(
      appBar: AppBar(
        actions: [
          // Theme toggle button
          IconButton(
            onPressed: (){
              // ref.read(isDarkModeProvider.notifier).update((state) => !state);
              ref.read(themeNotifierProvider.notifier).toggleDarkmode();
            }, 
            icon: Icon(isDarkMode ? Icons.dark_mode_outlined : Icons.light_mode_outlined)
          )
        ],
      ),
      
      body: UnfocusOnTap(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [

                // App logo
                // const Image(image: AssetImage('assets/images/logo-color-fixflats-light.png'), width: double.infinity,),
                // Alternative design option:
                // const Image(image: AssetImage('assets/images/PANTALLA-APP.png'), height: 250, width: 300,),

                // Debug Space
                // Container(
                //   height: 340, 
                //   width: 340, 
                //   color: Colors.blue[400],
                //   child: Center(child: Text('Logo Placeholder')),
                // ),

                const SizedBox(height: 20),

                // Name field
                TextField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Nombre',
                    border: OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 20),

                // Email field  
                TextField(
                  controller: _emailController,
                  decoration: const InputDecoration(
                    labelText: 'Correo electrónico',
                    border: OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 20),

                // Password field
                TextField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Contraseña',
                    border: OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 30),

                const SizedBox(height: 20),

                // Register button
                LoadingButton(
                  onPressed: signupState.state == SignupState.loading
                    ? null
                    : () async {
                        final selectedUserType = await UserTypeSelectionDialog.show(context);
                        if (selectedUserType == null) return;
                        signupController.onUserTypeChanged(selectedUserType);
                        final success = await signupController.handleSignup(
                          email: _emailController.text.trim(),
                          password: _passwordController.text.trim(),
                          name: _nameController.text.trim(),
                        );
                        if (success) {
                          _logger.info('Signup successful with email: ${_emailController.text.trim()}');
                        }
                      },
                  isLoading: signupState.state == SignupState.loading,
                  text: 'Registrarse',
                ),

              ],
            ),
          ),
        ),
      ),
    );
  }
}