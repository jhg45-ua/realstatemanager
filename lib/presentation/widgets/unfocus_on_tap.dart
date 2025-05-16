import 'package:flutter/material.dart';

// Widget que desenfoca cualquier campo de texto activo cuando se toca fuera de él.
// Coloca este widget alrededor de cualquier pantalla o widget que contenga campos de texto.
class UnfocusOnTap extends StatelessWidget {
  final Widget child;

  const UnfocusOnTap({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () {
        // Desenfoca cualquier campo de texto activo cuando se toca fuera de él
        FocusScope.of(context).unfocus();
      },
      child: child,
    );
  }
} 