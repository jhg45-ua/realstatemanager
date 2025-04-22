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
      body: _ConfigScreenView()
    );
  }
}

class _ConfigScreenView extends StatefulWidget {
  const _ConfigScreenView();

  @override
  State<_ConfigScreenView> createState() => _ConfigScreenViewState();
}

class _ConfigScreenViewState extends State<_ConfigScreenView> {
  bool isDarkMode = false;
  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        SwitchListTile(
          title: Text('Light/Dark mode'),
          subtitle: Text('Change between Light or Dark mode'),
          value: isDarkMode, 
          onChanged: (value) => setState(() {
            isDarkMode = !isDarkMode;
          })
        )
      ],
    );
  }
}
