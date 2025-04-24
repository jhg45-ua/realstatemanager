<<<<<<< HEAD
import 'package:flutter/cupertino.dart';
=======
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:flutter/material.dart';

>>>>>>> master
import 'package:realstatemanager/confg/router/app_router.dart';
import 'package:realstatemanager/confg/theme/app_theme.dart';
import 'package:realstatemanager/presentation/providers/providers.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
  runApp(const ProviderScope(child: MainApp()));
}

class MainApp extends ConsumerWidget {
  const MainApp({super.key});

  @override
<<<<<<< HEAD
  Widget build(BuildContext context) {
    return CupertinoApp.router(
      debugShowCheckedModeBanner: false,
      theme: AppTheme(selectedColor: 1).getTheme(),
=======
  Widget build(BuildContext context, WidgetRef ref) {
    final AppTheme appTheme = ref.watch(themeNotifierProvider);

    return MaterialApp.router(
      title: 'FixFlats',
      debugShowCheckedModeBanner: false,
      theme: appTheme.getTheme(),
>>>>>>> master
      routerConfig: appRouter,
    );
  }
}