import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

// Custom navigation bar for the app
class CustomNavigationBar extends StatelessWidget {
  const CustomNavigationBar({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return NavigationBar(destinations: [
      Column(children: [
        IconButton(
          onPressed: () {context.go('/home');},
          icon: Icon(Icons.home_filled)
        ),
        Text('Home')
      ]),
      Column(children: [
        IconButton(
          onPressed: () {context.go('/profile');},
          icon: Icon(Icons.account_circle_outlined)
        ),
        Text('Profile')
      ]),
    ]);
  }
}