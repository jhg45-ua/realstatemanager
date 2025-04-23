import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class CustomAppbar extends StatelessWidget implements PreferredSizeWidget {

  final String title;
  final List<Widget>? actions;

  const CustomAppbar({
    super.key, 
    required this.title, 
    this.actions
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(title, style: Theme.of(context).textTheme.titleMedium),
      actions: [
          // Acciones predeterminadas
          IconButton(onPressed: (){}, icon: Icon(Icons.notifications_active_outlined), tooltip: 'Notificaciones',),
          IconButton(onPressed: (){context.push('/config');}, icon: Icon(Icons.settings), tooltip: 'Configuración',),

          // Si hay acciones extra se agregan
          if (actions != null) ...actions!,
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}