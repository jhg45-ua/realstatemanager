import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Custom AppBar widget with consistent styling and default actions
/// Provides notifications and settings buttons by default, with optional additional actions
class CustomAppbar extends StatelessWidget implements PreferredSizeWidget {

  final String title;
  final List<Widget>? actions;

  const CustomAppbar({super.key, required this.title, this.actions});

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(title, style: Theme.of(context).textTheme.titleMedium),
      actions: [
          // Default actions available in all screens
          IconButton(
            onPressed: null,
            icon: Icon(Icons.notifications_active_outlined), 
            tooltip: 'Notifications',
          ),
          IconButton(
            onPressed: (){context.push('/config');}, 
            icon: Icon(Icons.settings), 
            tooltip: 'Settings',
          ),
          IconButton(
            onPressed: () => context.push('/add-apartment'),
            icon: const Icon(Icons.apartment),
            tooltip: 'Añadir Apartamento',
          ),
          // Add any additional actions passed as parameter
          if (actions != null) ...actions!,
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}