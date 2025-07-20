import 'package:flutter/material.dart';
import 'package:realstatemanager/domain/models/models.dart';

// Dialog that appears when a user is missing a user type
class MissingUserTypeDialog extends StatelessWidget {
  const MissingUserTypeDialog({super.key});

  // Shows the dialog
  static Future<UserType?> show(BuildContext context) {
    return showDialog<UserType>(
      context: context,
      barrierDismissible: false,
      builder: (context) => const MissingUserTypeDialog(),
    );
  }

  // Builds the dialog
  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Configuración de Cuenta'),
      content: const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Tu cuenta necesita configuración adicional.',
            style: TextStyle(fontSize: 16),
          ),
          SizedBox(height: 16),
          Text(
            'Por favor, selecciona tu tipo de usuario:',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          ),
        ],
      ),
      actions: [
        Column(
          children: [
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => Navigator.of(context).pop(UserType.owner),
                icon: const Icon(Icons.home),
                label: const Text('Propietario'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => Navigator.of(context).pop(UserType.company),
                icon: const Icon(Icons.business),
                label: const Text('Empresa de Mantenimiento'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => Navigator.of(context).pop(UserType.operator),
                icon: const Icon(Icons.build),
                label: const Text('Operario'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
