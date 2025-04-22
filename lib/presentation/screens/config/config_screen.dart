import 'package:flutter/material.dart';

class ConfigScreen extends StatelessWidget {
  static const String name = 'config_screen';
  const ConfigScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Configuration'),
      ),
      body: Placeholder(),
    );
  }
}