import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class CustomAppbar extends StatelessWidget implements PreferredSizeWidget {

  final String title;

  const CustomAppbar({
    super.key, 
    required this.title, 
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(title, style: Theme.of(context).textTheme.titleLarge),
      actions: [
          IconButton(onPressed: (){}, icon: Icon(Icons.notifications_active_outlined)),
          IconButton(onPressed: (){context.push('/config');}, icon: Icon(Icons.settings))
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}