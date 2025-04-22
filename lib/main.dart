import 'package:flutter/material.dart';
import 'package:realstatemanager/confg/router/app_router.dart';
import 'package:realstatemanager/confg/theme/app_theme.dart';

void main(){
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      theme: AppTheme(selectedColor: 0).getTheme(),
      routerConfig: appRouter,
    );
  }
}