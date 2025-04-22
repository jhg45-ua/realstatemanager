import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class HomeScreen extends StatelessWidget {
  static const String name = 'home_screen';

  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('FixFlats', style: Theme.of(context).textTheme.titleLarge),
        actions: [

          IconButton(onPressed: (){}, icon: Icon(Icons.account_circle_outlined)),
          IconButton(onPressed: (){context.push('/config');}, icon: Icon(Icons.settings))
        ],
      ),
      body: Placeholder(),
    );
  }
}