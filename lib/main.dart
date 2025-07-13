import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:flutter/material.dart';

import 'package:realstatemanager/confg/logging_config.dart';
import 'package:realstatemanager/confg/router/app_router.dart';
import 'package:realstatemanager/confg/theme/app_theme.dart';
import 'package:realstatemanager/presentation/providers/providers.dart';

/// Main entry point of the application
/// Initializes the Flutter app with necessary configurations
void main() async {
  // Ensure Flutter bindings are initialized before running the app
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize the logging system
  LoggingConfig.initialize();
  
  // Load environment variables from .env file
  await dotenv.load(fileName: ".env");
  
  // Run the app with Riverpod state management
  runApp(const ProviderScope(child: MainApp()));
}

/// Main application widget using Riverpod for state management
/// This widget sets up the app theme and routing configuration
class MainApp extends ConsumerWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch the theme provider for dynamic theme changes
    final AppTheme appTheme = ref.watch(themeNotifierProvider);

    return MaterialApp.router(
      title: 'FixFlats',
      debugShowCheckedModeBanner: false,
      theme: appTheme.getTheme(),
      routerConfig: appRouter,
    );
  }
}