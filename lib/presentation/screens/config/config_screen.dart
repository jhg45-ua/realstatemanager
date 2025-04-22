import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:realstatemanager/presentation/providers/theme_providers.dart';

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

class _ConfigScreenView extends ConsumerWidget {
  const _ConfigScreenView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDarkMode = ref.watch(themeNotifierProvider).isDarkMode;

    return ListView(
      children: [
        SwitchListTile(
          title: Text('Light/Dark mode'),
          subtitle: Text('Change between Light or Dark mode'),
          value: isDarkMode, 
          onChanged: (value) {
            ref.read(themeNotifierProvider.notifier).toggleDarkmode();
          }
        )
      ],
    );
  }
}