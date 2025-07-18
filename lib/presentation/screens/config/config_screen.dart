import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:realstatemanager/confg/theme/app_theme.dart';
import 'package:realstatemanager/presentation/providers/providers.dart';

// Config screen that allows users to configure the app
// Provides a list of options for the user to configure the app
class ConfigScreen extends StatelessWidget {
  static const String name = 'config_screen';
  const ConfigScreen({super.key});

  // Build the screen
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

// Config screen view that allows users to configure the app
// Provides a list of options for the user to configure the app
class _ConfigScreenView extends ConsumerWidget {
  const _ConfigScreenView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDarkMode = ref.watch(themeNotifierProvider).isDarkMode;
    final List<Color> colors = ref.watch(colorListProvider);
    final int selectedColor = ref.watch(themeNotifierProvider).selectedColor;

    return ListView(
      children: [
        SwitchListTile(
          title: Text('Modo Claro/Oscuro'),
          subtitle: Text('Cambia entre el modo claro o oscuro'),
          value: isDarkMode, 
          onChanged: (value) {
            ref.read(themeNotifierProvider.notifier).toggleDarkmode();
          }
        ),
        const Divider(),
        Padding(padding: EdgeInsets.fromLTRB(10, 0, 0, 0),child: const Text('Selecciona un color de tema: ')),
        const SizedBox(height: 8),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: colors.length,
          itemBuilder: (context, index) {
            final color = colors[index];
            final colorName = colorNamesMap[color] ?? 'Color $index';

            return RadioListTile(
              title: Text('Tema $colorName', style: TextStyle(color: color)),
              subtitle: Text('ARGB32: ${color.toARGB32()}'),
              value: index, 
              groupValue: selectedColor, 
              onChanged: (value) {
                ref.read(themeNotifierProvider.notifier)
                  .changeColorIndex(index);
              }
            );
          }
        )
      ],
    );
  }
}