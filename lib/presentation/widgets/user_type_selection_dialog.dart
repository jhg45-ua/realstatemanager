import 'package:flutter/material.dart';
import 'package:realstatemanager/domain/models/models.dart';

// Dialog that appears when a user is missing a user type
class UserTypeSelectionDialog extends StatelessWidget {
  const UserTypeSelectionDialog({super.key});

  // Shows the dialog
  static Future<UserType?> show(BuildContext context) {
    return showDialog<UserType>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) => const UserTypeSelectionDialog(),
    );
  }

  // Builds the dialog
  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Selecciona tu tipo de usuario'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Por favor, selecciona tu rol en la aplicación:'),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(UserType.owner),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.home),
                SizedBox(width: 8),
                Text('Propietario'),
              ],
            ),
          ),
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(UserType.company),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.business),
                SizedBox(width: 8),
                Text('Empresa (WIP)'),
              ],
            ),
          ),
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(UserType.operator),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.build),
                SizedBox(width: 8),
                Text('Operario (WIP)'),
              ],
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
      ],
    );
  }
} 