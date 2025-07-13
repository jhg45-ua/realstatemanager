import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';

import 'package:go_router/go_router.dart';
import 'package:icons_plus/icons_plus.dart';

import 'package:realstatemanager/confg/logging_config.dart';
import 'package:realstatemanager/presentation/providers/providers.dart';
import 'package:realstatemanager/presentation/widgets/widgets.dart';
import 'package:realstatemanager/presentation/controllers/controllers.dart';

/// Login screen that allows users to authenticate using email/password or Google OAuth
/// Provides a form-based login interface with social authentication options
class LoginScreen extends ConsumerStatefulWidget {
  static const String name = 'login_screen';
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenView();
}

class _LoginScreenView extends ConsumerState<LoginScreen> {
  static final Logger _logger = LoggingConfig.getLogger('LoginScreen');
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isGoogleLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = ref.watch(themeNotifierProvider).isDarkMode;
    final loginState = ref.watch(loginControllerProvider);
    final loginController = ref.read(loginControllerProvider.notifier);

    // Listen for login state changes to handle errors and success
    ref.listen(loginControllerProvider, (previous, current) async {
      if (current.state == LoginState.error && current.errorMessage != null) {
        setState(() { _isGoogleLoading = false; });
        showCustomSnackbar(context, current.errorMessage!);
      } else if (current.state == LoginState.success) {
        setState(() { _isGoogleLoading = false; });
        showCustomSnackbar(context, 'Login successful');
        context.go('/home');
      }
    });

    return Scaffold(
      appBar: AppBar(
        actions: [
          // Theme toggle button
          IconButton(
            onPressed: () {
              ref.read(themeNotifierProvider.notifier).toggleDarkmode();
            },
            icon: Icon(isDarkMode ? Icons.dark_mode_outlined : Icons.light_mode_outlined),
          ),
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
                const Image(image: AssetImage('assets/images/logo-color-fixflats-light.png'), width: double.infinity,),
                // Alternative design option:
                // const Image(image: AssetImage('assets/images/PANTALLA-APP.png'), height: 300, width: 300,),

                // Debug spacing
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
                  children: [
                    Expanded(
                      child: LoadingButton(
                        onPressed: loginState.state == LoginState.loading || _isGoogleLoading
                            ? null
                            : () async {
                                final success = await loginController.handleEmailLogin(
                                  email: _emailController.text.trim(),
                                  password: _passwordController.text.trim(),
                                );
                                if (success) {
                                  _logger.info('Login successful with email: ${_emailController.text.trim()}');
                                }
                              },
                        isLoading: loginState.state == LoginState.loading && !_isGoogleLoading,
                        text: 'Iniciar Sesión',
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          context.push('/signup');
                        },
                        child: const Text('Registrarse'),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),
                const Text('O inicia sesión con'),
                const SizedBox(height: 20),

                LoadingButton(
                  onPressed: _isGoogleLoading
                      ? null
                      : () async {
                          setState(() { _isGoogleLoading = true; });
                          await loginController.handleGoogleLoginWithFlow(
                            onSelectUserType: () async {
                              final selectedUserType = await UserTypeSelectionDialog.show(context);
                              if (selectedUserType == null) return null;
                              loginController.onUserTypeChanged(selectedUserType);
                              return selectedUserType;
                            },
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
                  isLoading: _isGoogleLoading,
                  text: 'Iniciar sesión con Google',
                  iconWidget: Brand(Brands.google),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
